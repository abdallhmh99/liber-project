<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use App\Models\BorrowOrder;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class BorrowOrderController extends Controller
{
    public function myOrders(Request $request)
    {
        $orders = BorrowOrder::with(['items.book'])
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'orders' => $orders
        ]);
    }

    public function borrow(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'borrower_home_address'=> ['nullable', 'string', 'max:255'],
            'payment_info'        => ['nullable', 'string', 'max:255'],
            'items'               => ['required', 'array', 'min:1'],
            'items.*.book_id'     => ['required', 'exists:books,id'],
            'items.*.quantity'    => ['sometimes', 'integer', 'min:1'],
            'items.*.return_date' => ['required', 'date', 'after:today'],
        ]);

        $borrowerHomeAddress = $validated['borrower_home_address'] ?? $user->borrower_home_address;
        $paymentInfo = $validated['payment_info'] ?? $user->payment_info;

        if (!$borrowerHomeAddress && !$paymentInfo)
        {
            throw ValidationException::withMessages([
                'borrower_home_address' => ['Borrower home address is required.'],
                'payment_info' => ['Payment information is required.'],
            ]);
        }
        else if(!$borrowerHomeAddress)
        {
            throw ValidationException::withMessages([
                'borrower_home_address' => ['Borrower home address is required.'],
            ]);
        }
        else if(!$paymentInfo)
        {
            throw ValidationException::withMessages([
                'payment_info' => ['Payment information is required.'],
            ]);
        }

        $order = DB::transaction(function () use ($user, $validated, $borrowerHomeAddress, $paymentInfo)
        {
            $order = BorrowOrder::create([
                'user_id'        => $user->id,
                'borrower_home_address'       => $borrowerHomeAddress,
                'payment_info'   => $paymentInfo,
                'status'         => 'preparing',
                'payment_status' => 'unpaid',
                'stock_deducted' => false,
            ]);

            foreach ($validated['items'] as $item)
            {
                $itemQuantity = $item['quantity'] ?? 1;
                $book = Book::findOrFail($item['book_id']);

                if ($book->quantity < $itemQuantity) {
                    throw ValidationException::withMessages([
                        'items' => ["the required quantity ({$book->title}) is not available right now"],
                    ]);
                }

                $order->items()->create([
                    'book_id'     => $book->id,
                    'quantity'    => $itemQuantity,
                    'return_date' => $item['return_date'],
                ]);
            }

            return $order->load('items.book');
        });

        return response()->json([
            'message' => 'borrow order created successfully',
            'order' => $order
        ], 201);
    }

  public function statusUpdate(Request $request, int $id)
{
    if ($request->user()->role !== 'admin') {
        return response()->json([
            'message' => 'Only admins can update order status'
        ], 403);
    }

    $validated = $request->validate([
        'status' => ['required', 'in:preparing,shipped,received']
    ]);

    $order = BorrowOrder::with('items.book')->findOrFail($id);

    DB::transaction(function () use ($order, $validated) {

        $newStatus = $validated['status'];

        if ($newStatus === 'shipped' && !$order->stock_deducted) {

            foreach ($order->items as $item) {

                $book = Book::lockForUpdate()->findOrFail($item->book_id);

                if ($book->quantity < $item->quantity) {
                    throw ValidationException::withMessages([
                        'status' => [
                            "Not enough quantity of book: {$book->title}"
                        ],
                    ]);
                }

                $book->decrement('quantity', $item->quantity);
            }

            $order->stock_deducted = true;
        }

        $order->status = $newStatus;
        $order->save();
    });

    return response()->json([
        'message' => 'Order status updated successfully',
        'order' => $order->fresh('items.book')
    ]);
}
    public function allOrders(Request $request)
{
    if ($request->user()->role !== 'admin') {
        return response()->json([
            'message' => 'Only admins can view all orders'
        ], 403);
    }

    $orders = BorrowOrder::with(['items.book', 'user'])
        ->latest()
        ->get();

    return response()->json([
        'orders' => $orders
    ]);
}
public function paymentStatusUpdate(Request $request, int $id)
{
    if ($request->user()->role !== 'admin') {
        return response()->json([
            'message' => 'Only admins can update payment status'
        ], 403);
    }

    $validated = $request->validate([
        'payment_status' => ['required', 'in:paid,unpaid']
    ]);

    $order = BorrowOrder::findOrFail($id);

    $order->payment_status = $validated['payment_status'];
    $order->save();

    return response()->json([
        'message' => 'Payment status updated successfully',
        'order' => $order
    ]);
}
}

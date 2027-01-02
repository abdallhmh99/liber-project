<?php

namespace App\Http\Controllers;

use App\Models\Book;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    // Display user's favorite books
    public function index(Request $request)
    {
        $favorites = $request->user()
            ->favorites()
            ->with('book.category')
            ->get();

        return response()->json($favorites);
    }

    // Add a book to favorites
    public function store(Request $request, int $bookId)
    {
        $book = Book::findOrFail($bookId);

        $favorite = $request->user()
            ->favorites()
            ->firstOrCreate([
                'book_id' => $book->id,
            ]);

        return response()->json([
            'message' => 'Book added to favorites successfully',
            'favorite' => $favorite->load('book.category'),
        ], 201);
    }

    // Remove a book from favorites
    public function destroy(Request $request, int $bookId)
    {
        $favorite = $request->user()
            ->favorites()
            ->where('book_id', $bookId)
            ->firstOrFail();

        $favorite->delete();

        return response()->json([
            'message' => 'Book removed from favorites successfully',
        ]);
    }
}
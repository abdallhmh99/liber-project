<?php

namespace App\Http\Controllers;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Http\Request;

class BookController extends Controller
{
    public function index()
    {
        return response()->json(Book::with('category')->get());
    }
    private function clean(string $text): string
    {
        return trim((string) preg_replace('/\s+/u', ' ', $text));
    }
    public function store(Request $request)
{
    $data = $request->validate([
        'category_id' => 'required|exists:categories,id',
        'title'       => 'required|string|max:255',
        'author'      => 'required|string|max:255',
        'quantity'    => 'required|integer|min:1',
        'price'       => 'required|numeric|min:0',
        'description' => 'nullable|string',
        'cover'       => 'required|image|max:2048',
    ]);

    $title  = $this->clean($data['title']);
    $author = $this->clean($data['author']);

    $book = Book::whereRaw('LOWER(title) = ?', [mb_strtolower($title)])
        ->whereRaw('LOWER(author) = ?', [mb_strtolower($author)])
        ->first();

    if ($book) {
        $book->increment('quantity', $data['quantity']);

        return response()->json($book->load('category'), 200);
    }

    $path = $request->file('cover')->store('books', 'public');

    $book = Book::create([
        'category_id' => $data['category_id'],
        'title'       => $title,
        'author'      => $author,
        'quantity'    => $data['quantity'],
        'price'       => $data['price'],
        'description' => $data['description'] ?? null,
        'cover_image' => $path,
    ]);

    return response()->json($book->load('category'), 201);
}

public function viewBooks(Request $request)
    {
        $query = Book::with('category');

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        return response()->json($query->latest()->get());
    }
public function searchBooks(Request $request)
{
    $data = $request->validate([
        'search' => 'required|string|max:255',
        'category_id' => 'nullable|exists:categories,id',
    ]);

    $query = Book::with('category');

    if (!empty($data['category_id'])) {
        $query->where('category_id', $data['category_id']);
    }

    $query->where('title', 'LIKE', '%' . $data['search'] . '%');

    return response()->json($query->get());
}
public function show(int $id)
{
    $book = Book::with('category')->findOrFail($id);

    return response()->json($book);
}
}

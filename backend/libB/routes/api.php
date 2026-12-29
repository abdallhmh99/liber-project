<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\BookController;
use App\Http\Controllers\CategoryController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
Route::post('/books', [BookController::class, 'store']);
    // ->middleware(['auth:sanctum', 'admin']);
Route::get('/books', [BookController::class, 'viewBooks']);
Route::post('/categories', [CategoryController::class, 'store']); // ->middleware(['auth:sanctum', 'admin']);
Route::get('/books/search', [BookController::class, 'searchBooks']);
Route::get('/books/{id}', [BookController::class, 'show']);
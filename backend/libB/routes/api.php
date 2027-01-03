<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BorrowOrderController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\FavoriteController;

// User
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// Books
Route::post('/books', [BookController::class, 'store']);
Route::get('/books', [BookController::class, 'viewBooks']);
Route::get('/books/search', [BookController::class, 'searchBooks']);
Route::get('/books/{id}', [BookController::class, 'show']);

// Categories
Route::post('/categories', [CategoryController::class, 'store']);

//favorite
Route::get('/favorites', [FavoriteController::class, 'index']);
Route::post('/favorites/{bookId}', [FavoriteController::class, 'store']);
Route::delete('/favorites/{bookId}', [FavoriteController::class, 'destroy']);

// Authentication
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Borrow Orders - Admin
Route::middleware('auth:sanctum')->group(function () {

    Route::get('/orders', [BorrowOrderController::class, 'allOrders']);

    Route::patch('/orders/{id}/status', [BorrowOrderController::class, 'statusUpdate']);

    Route::patch('/orders/{id}/payment-status', [BorrowOrderController::class, 'paymentStatusUpdate']);

});
// Borrow Orders
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/my-orders', [BorrowOrderController::class, 'myOrders']);
    Route::get('/my-orders/{id}', [BorrowOrderController::class, 'mySpecificOrder']);
    Route::post('/borrow-orders', [BorrowOrderController::class, 'borrow']);
    Route::patch('/borrow-orders/{id}/status', [BorrowOrderController::class, 'updateStatus']);
});

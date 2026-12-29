<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BorrowOrderController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/my-orders', [BorrowOrderController::class, 'myOrders']);
    Route::get('/my-orders/{id}', [BorrowOrderController::class, 'mySpecificOrder']);
    Route::post('/borrow-orders', [BorrowOrderController::class, 'borrow']);
    Route::patch('/borrow-orders/{id}/status', [BorrowOrderController::class, 'updateStatus']);
});

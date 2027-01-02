<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BorrowOrderController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PasswordResetController;

Route::prefix('register')->group(function() {
    Route::post('/send-otp', [AuthController::class, 'sendRegisterOtp']);
    Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);
    Route::post('/', [AuthController::class, 'register']);
});
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/my-orders', [BorrowOrderController::class, 'myOrders']);
    Route::get('/my-orders/{id}', [BorrowOrderController::class, 'mySpecificOrder']);
    Route::post('/borrow-orders', [BorrowOrderController::class, 'borrow']);
    Route::patch('/borrow-orders/{id}/status', [BorrowOrderController::class, 'statusUpdate']);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::patch('/notifications/{id}/read', [NotificationController::class, 'markAsRead']);
    Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
});

Route::prefix('password')->group(function () {
    Route::post('/send-otp', [PasswordResetController::class, 'sendPasswordResetOtp']);
    Route::post('/verify-otp', [PasswordResetController::class, 'verifyOtp']);
    Route::post('/reset', [PasswordResetController::class, 'resetPassword']);
});

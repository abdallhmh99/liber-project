<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('borrow_orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('borrower_home_address');
	        $table->string('payment_info');
            $table->enum('borrow_order_status', ['preparing', 'shipped', 'received'])->default('preparing');
            $table->enum('payment_status', ['unpaid', 'paid'])->default('unpaid');
            $table->boolean('stock_deducted')->default(false);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('borrow_orders');
    }
};

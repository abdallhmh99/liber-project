<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BorrowOrder extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'borrower_home_address',
        'payment_info',
        'status',
        'payment_status',
        'stock_deducted',
    ];

    protected function casts(): array
    {
        return [
            'stock_deducted' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function borrow_order_items(): HasMany
    {
        return $this->hasMany(BorrowOrderItem::class);
    }
}

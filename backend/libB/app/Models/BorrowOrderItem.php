<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BorrowOrderItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'borrow_order_id',
        'book_id',
        'quantity',
        'return_date',
    ];

    protected function casts(): array
    {
        return [
            'quantity' => 'integer',
            'return_date' => 'date',
        ];
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(BorrowOrder::class, 'borrow_order_id');
    }

    public function book(): BelongsTo
    {
        return $this->belongsTo(Book::class, 'book_id');
    }
}

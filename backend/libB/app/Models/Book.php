<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Book extends Model
{
    use HasFactory;

    protected $fillable = [
        'category_id',
        'cover_image',
         'title',
        'author',
        'quantity',
        'price',
        'description',
        'cover_image',
    ];

    protected function casts(): array
    {
        return [
            'price'     => 'decimal:2',
            'quantity'  => 'integer',
        ];
    }
     
    protected $appends = ['cover_url'];

public function getCoverUrlAttribute(): ?string
{
    return $this->cover_image ? asset('storage/'.$this->cover_image) : null;
}
    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(BorrowOrderItem::class);
    }
    public function favorites(): HasMany
{
    return $this->hasMany(Favorite::class);
}
}

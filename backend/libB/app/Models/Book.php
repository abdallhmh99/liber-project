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

    protected $appends = ['cover_url'];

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

    public function getCoverURLAttribute(): ?string
    {
        if(!$this->cover) {
            return null;
        }

        if(str_starts_with($this->cover, 'http://')){
            return $this->cover;
        }

        return asset('storage/' . $this->cover);
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(BorrowOrderItem::class);
    }
}

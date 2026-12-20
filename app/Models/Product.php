<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Product extends Model
{
    protected $fillable = [
        'nama',
        'deskripsi',
        'harga',
        'stok',
        'gambar',
    ];

    protected $hidden = ['gambar'];

    protected $appends = ['gambar_url'];

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function getGambarUrlAttribute()
    {
        return $this->gambar
            ? url("/api/products/{$this->id}/gambar")
            : null;
    }
}
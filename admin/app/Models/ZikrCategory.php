<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ZikrCategory extends Model
{
    protected $fillable = ['title', 'icon', 'published', 'sort'];

    protected $casts = [
        'published' => 'boolean',
    ];

    public function adhkar(): HasMany
    {
        return $this->hasMany(Zikr::class, 'category_id');
    }
}

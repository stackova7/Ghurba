<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Zikr extends Model
{
    protected $table = 'adhkar';

    protected $fillable = ['category_id', 'text', 'count', 'source', 'note', 'published', 'sort'];

    protected $casts = [
        'published' => 'boolean',
    ];

    public function category(): BelongsTo
    {
        return $this->belongsTo(ZikrCategory::class, 'category_id');
    }
}

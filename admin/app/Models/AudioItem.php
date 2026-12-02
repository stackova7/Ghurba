<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AudioItem extends Model
{
    protected $fillable = ['title', 'reciter', 'url', 'file', 'published', 'sort'];

    protected $casts = [
        'published' => 'boolean',
    ];

    /** الرابط النهائي الذي يستهلكه التطبيق. */
    public function resolvedUrl(): ?string
    {
        if ($this->file) {
            return asset('storage/' . $this->file);
        }

        return $this->url;
    }
}

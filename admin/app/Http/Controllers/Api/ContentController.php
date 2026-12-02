<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AudioItem;
use App\Models\ZikrCategory;
use Illuminate\Http\JsonResponse;

/**
 * واجهة المحتوى العامة — يستهلكها تطبيق غرباء.
 * GET /api/v1/adhkar  → التصنيفات مع أذكارها المنشورة
 * GET /api/v1/audio   → الصوتيات المنشورة
 */
class ContentController extends Controller
{
    public function adhkar(): JsonResponse
    {
        $categories = ZikrCategory::query()
            ->where('published', true)
            ->orderBy('sort')
            ->with(['adhkar' => fn ($q) => $q->where('published', true)->orderBy('sort')])
            ->get()
            ->map(fn (ZikrCategory $c) => [
                'id' => $c->id,
                'title' => $c->title,
                'icon' => $c->icon,
                'adhkar' => $c->adhkar->map(fn ($z) => [
                    'id' => $z->id,
                    'text' => $z->text,
                    'count' => $z->count,
                    'source' => $z->source,
                    'note' => $z->note,
                ])->values(),
            ])
            ->values();

        return response()->json(['categories' => $categories]);
    }

    public function audio(): JsonResponse
    {
        $items = AudioItem::query()
            ->where('published', true)
            ->orderBy('sort')
            ->get()
            ->map(fn (AudioItem $a) => [
                'id' => $a->id,
                'title' => $a->title,
                'reciter' => $a->reciter,
                'url' => $a->resolvedUrl(),
            ])
            ->filter(fn ($a) => ! empty($a['url']))
            ->values();

        return response()->json(['audio' => $items]);
    }
}

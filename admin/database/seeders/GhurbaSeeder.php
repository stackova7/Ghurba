<?php

namespace Database\Seeders;

use App\Models\ZikrCategory;
use Illuminate\Database\Seeder;

class GhurbaSeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['title' => 'أذكار الصباح والمساء', 'icon' => 'sun', 'sort' => 1],
            ['title' => 'للقلق والهم', 'icon' => 'cloud', 'sort' => 2],
            ['title' => 'للاستغفار', 'icon' => 'heart', 'sort' => 3],
            ['title' => 'قبل النوم', 'icon' => 'moon', 'sort' => 4],
            ['title' => 'للشكر', 'icon' => 'plant', 'sort' => 5],
            ['title' => 'للهداية', 'icon' => 'compass', 'sort' => 6],
        ];

        foreach ($categories as $category) {
            ZikrCategory::firstOrCreate(['title' => $category['title']], $category);
        }
    }
}

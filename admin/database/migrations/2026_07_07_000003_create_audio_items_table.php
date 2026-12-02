<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('audio_items', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('reciter')->nullable();
            // إما رابط خارجي مباشر لملف MP3...
            $table->string('url')->nullable();
            // ...أو ملف مرفوع عبر اللوحة (يُخزن في storage/app/public/audio)
            $table->string('file')->nullable();
            $table->boolean('published')->default(true);
            $table->unsignedInteger('sort')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('audio_items');
    }
};

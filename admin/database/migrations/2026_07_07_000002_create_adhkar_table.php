<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('adhkar', function (Blueprint $table) {
            $table->id();
            $table->foreignId('category_id')->constrained('zikr_categories')->cascadeOnDelete();
            $table->text('text');
            $table->unsignedInteger('count')->default(1);
            $table->string('source')->nullable();
            $table->text('note')->nullable();
            $table->boolean('published')->default(true);
            $table->unsignedInteger('sort')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('adhkar');
    }
};

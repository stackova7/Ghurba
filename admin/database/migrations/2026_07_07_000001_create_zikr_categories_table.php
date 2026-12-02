<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('zikr_categories', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            // أيقونة العرض في التطبيق: sun | cloud | heart | moon | plant | compass | star
            $table->string('icon')->default('star');
            $table->boolean('published')->default(true);
            $table->unsignedInteger('sort')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('zikr_categories');
    }
};

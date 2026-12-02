<?php

use App\Http\Controllers\Api\ContentController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('adhkar', [ContentController::class, 'adhkar']);
    Route::get('audio', [ContentController::class, 'audio']);
});

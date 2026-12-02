<?php

namespace App\Filament\Resources\ZikrCategoryResource\Pages;

use App\Filament\Resources\ZikrCategoryResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListZikrCategories extends ListRecords
{
    protected static string $resource = ZikrCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [Actions\CreateAction::make()->label('إضافة تصنيف')];
    }
}

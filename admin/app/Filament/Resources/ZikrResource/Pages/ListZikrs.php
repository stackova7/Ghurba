<?php

namespace App\Filament\Resources\ZikrResource\Pages;

use App\Filament\Resources\ZikrResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListZikrs extends ListRecords
{
    protected static string $resource = ZikrResource::class;

    protected function getHeaderActions(): array
    {
        return [Actions\CreateAction::make()->label('إضافة ذكر')];
    }
}

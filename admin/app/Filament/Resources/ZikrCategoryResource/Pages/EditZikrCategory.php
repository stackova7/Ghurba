<?php

namespace App\Filament\Resources\ZikrCategoryResource\Pages;

use App\Filament\Resources\ZikrCategoryResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditZikrCategory extends EditRecord
{
    protected static string $resource = ZikrCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [Actions\DeleteAction::make()];
    }
}

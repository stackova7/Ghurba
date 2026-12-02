<?php

namespace App\Filament\Resources\ZikrResource\Pages;

use App\Filament\Resources\ZikrResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditZikr extends EditRecord
{
    protected static string $resource = ZikrResource::class;

    protected function getHeaderActions(): array
    {
        return [Actions\DeleteAction::make()];
    }
}

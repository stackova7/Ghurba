<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ZikrCategoryResource\Pages;
use App\Models\ZikrCategory;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class ZikrCategoryResource extends Resource
{
    protected static ?string $model = ZikrCategory::class;

    protected static ?string $navigationIcon = 'heroicon-o-folder';
    protected static ?string $navigationLabel = 'تصنيفات الأذكار';
    protected static ?string $modelLabel = 'تصنيف';
    protected static ?string $pluralModelLabel = 'تصنيفات الأذكار';
    protected static ?int $navigationSort = 1;

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\TextInput::make('title')
                ->label('اسم التصنيف')
                ->required()
                ->maxLength(100),
            Forms\Components\Select::make('icon')
                ->label('الأيقونة في التطبيق')
                ->options([
                    'sun' => 'شمس (أذكار الصباح)',
                    'cloud' => 'غيمة (للقلق)',
                    'heart' => 'قلب (للاستغفار)',
                    'moon' => 'هلال (قبل النوم)',
                    'plant' => 'نبتة (للشكر)',
                    'compass' => 'بوصلة (للهداية)',
                    'star' => 'نجمة (عام)',
                ])
                ->default('star')
                ->required(),
            Forms\Components\TextInput::make('sort')
                ->label('الترتيب')
                ->numeric()
                ->default(0),
            Forms\Components\Toggle::make('published')
                ->label('منشور')
                ->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('title')->label('التصنيف')->searchable(),
                Tables\Columns\TextColumn::make('adhkar_count')->counts('adhkar')->label('عدد الأذكار'),
                Tables\Columns\IconColumn::make('published')->boolean()->label('منشور'),
                Tables\Columns\TextColumn::make('sort')->label('الترتيب')->sortable(),
            ])
            ->defaultSort('sort')
            ->actions([
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListZikrCategories::route('/'),
            'create' => Pages\CreateZikrCategory::route('/create'),
            'edit' => Pages\EditZikrCategory::route('/{record}/edit'),
        ];
    }
}

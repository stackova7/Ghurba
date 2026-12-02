<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ZikrResource\Pages;
use App\Models\Zikr;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class ZikrResource extends Resource
{
    protected static ?string $model = Zikr::class;

    protected static ?string $navigationIcon = 'heroicon-o-sparkles';
    protected static ?string $navigationLabel = 'الأذكار';
    protected static ?string $modelLabel = 'ذكر';
    protected static ?string $pluralModelLabel = 'الأذكار';
    protected static ?int $navigationSort = 2;

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Select::make('category_id')
                ->label('التصنيف')
                ->relationship('category', 'title')
                ->required(),
            Forms\Components\Textarea::make('text')
                ->label('نص الذكر')
                ->required()
                ->rows(5)
                ->columnSpanFull(),
            Forms\Components\TextInput::make('count')
                ->label('عدد التكرار')
                ->numeric()
                ->default(1)
                ->minValue(1),
            Forms\Components\TextInput::make('source')
                ->label('المصدر والتخريج (مثال: رواه البخاري)')
                ->maxLength(255),
            Forms\Components\Textarea::make('note')
                ->label('الفضل / ملاحظة (اختياري)')
                ->rows(2)
                ->columnSpanFull(),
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
                Tables\Columns\TextColumn::make('text')
                    ->label('الذكر')
                    ->limit(60)
                    ->searchable(),
                Tables\Columns\TextColumn::make('category.title')->label('التصنيف'),
                Tables\Columns\TextColumn::make('count')->label('التكرار'),
                Tables\Columns\IconColumn::make('published')->boolean()->label('منشور'),
            ])
            ->defaultSort('sort')
            ->filters([
                Tables\Filters\SelectFilter::make('category_id')
                    ->label('التصنيف')
                    ->relationship('category', 'title'),
            ])
            ->actions([
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListZikrs::route('/'),
            'create' => Pages\CreateZikr::route('/create'),
            'edit' => Pages\EditZikr::route('/{record}/edit'),
        ];
    }
}

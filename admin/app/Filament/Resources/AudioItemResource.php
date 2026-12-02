<?php

namespace App\Filament\Resources;

use App\Filament\Resources\AudioItemResource\Pages;
use App\Models\AudioItem;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class AudioItemResource extends Resource
{
    protected static ?string $model = AudioItem::class;

    protected static ?string $navigationIcon = 'heroicon-o-musical-note';
    protected static ?string $navigationLabel = 'الصوتيات';
    protected static ?string $modelLabel = 'مقطع صوتي';
    protected static ?string $pluralModelLabel = 'الصوتيات';
    protected static ?int $navigationSort = 3;

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\TextInput::make('title')
                ->label('العنوان (مثال: سورة الرحمن)')
                ->required()
                ->maxLength(255),
            Forms\Components\TextInput::make('reciter')
                ->label('القارئ')
                ->maxLength(255),
            Forms\Components\TextInput::make('url')
                ->label('رابط MP3 خارجي (اختياري إذا رفعت ملفاً)')
                ->url()
                ->maxLength(2048),
            Forms\Components\FileUpload::make('file')
                ->label('أو ارفع ملفاً صوتياً (MP3)')
                ->disk('public')
                ->directory('audio')
                ->acceptedFileTypes(['audio/mpeg', 'audio/mp4', 'audio/aac', 'audio/ogg'])
                ->maxSize(102400),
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
                Tables\Columns\TextColumn::make('title')->label('العنوان')->searchable(),
                Tables\Columns\TextColumn::make('reciter')->label('القارئ')->searchable(),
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
            'index' => Pages\ListAudioItems::route('/'),
            'create' => Pages\CreateAudioItem::route('/create'),
            'edit' => Pages\EditAudioItem::route('/{record}/edit'),
        ];
    }
}

<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ShiftResource\Pages;
use App\Models\Shift;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class ShiftResource extends Resource
{
    protected static ?string $model = Shift::class;
    protected static ?string $navigationIcon = 'heroicon-o-clock';
    protected static ?string $navigationLabel = 'Shift';
    protected static ?string $navigationGroup = 'ABSENSI';
    protected static ?int $navigationSort = 2;
    protected static ?string $modelLabel = 'Shift';
    protected static ?string $pluralModelLabel = 'Shift';
    
    public static function canViewAny(): bool
    {
        return true;
    }

    public static function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\TextInput::make('name')
                    ->required()
                    ->label('Nama Shift'),

                Forms\Components\TimePicker::make('start_time')
                    ->required()
                    ->label('Jam Masuk'),

                Forms\Components\TimePicker::make('end_time')
                    ->required()
                    ->label('Jam Keluar'),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')->label('Nama Shift'),
                Tables\Columns\TextColumn::make('start_time')->label('Masuk'),
                Tables\Columns\TextColumn::make('end_time')->label('Keluar'),
            ])
            ->actions([
                Tables\Actions\EditAction::make(),
            ])
            ->bulkActions([
                Tables\Actions\DeleteBulkAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListShifts::route('/'),
            'create' => Pages\CreateShift::route('/create'),
            'edit' => Pages\EditShift::route('/{record}/edit'),
        ];
    }
}
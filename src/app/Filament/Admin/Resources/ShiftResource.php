<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\ShiftResource\Pages;
use App\Models\Shift;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class ShiftResource extends Resource
{
                protected static ?string $model = Shift::class;

            protected static ?string $navigationIcon = 'heroicon-o-briefcase';

                protected static ?string $navigationLabel = 'Shifts';

                protected static ?string $navigationGroup = null;

                protected static ?int $navigationSort = 3;
                
                protected static ?string $modelLabel = 'Shift';

                protected static ?string $pluralModelLabel = 'Shift';

                public static function canViewAny(): bool
            {
                return true;
            }

            public static function canCreate(): bool
            {
                return true;
            }

            public static function canEdit($record): bool
            {
                return true;
            }

            public static function canDelete($record): bool
            {
                return true;
            }

    public static function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\TextInput::make('name')
                    ->label('Nama Shift')
                    ->required()
                    ->maxLength(255),

                Forms\Components\TimePicker::make('start_time')
                    ->label('Jam Masuk')
                    ->seconds(false)
                    ->required(),

                Forms\Components\TimePicker::make('end_time')
                    ->label('Jam Keluar')
                    ->seconds(false)
                    ->required(),

                Forms\Components\TextInput::make('late_tolerance')
                    ->label('Toleransi Telat (Menit)')
                    ->numeric()
                    ->default(15),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')
                    ->label('Nama Shift')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('start_time')
                    ->label('Jam Masuk'),

                Tables\Columns\TextColumn::make('end_time')
                    ->label('Jam Keluar'),

                Tables\Columns\TextColumn::make('late_tolerance')
                    ->label('Toleransi')
                    ->suffix(' menit'),

                Tables\Columns\TextColumn::make('employees_count')
                    ->label('Pegawai')
                    ->counts('employees')
                    ->badge(),

                Tables\Columns\TextColumn::make('created_at')
                    ->label('Dibuat')
                    ->dateTime('d M Y')
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([])
            ->actions([
                Tables\Actions\ViewAction::make(),
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ])
            ->bulkActions([
                Tables\Actions\BulkActionGroup::make([
                    Tables\Actions\DeleteBulkAction::make(),
                ]),
            ]);
    }

    public static function getRelations(): array
    {
        return [];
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
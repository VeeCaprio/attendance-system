<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\EmployeeResource\Pages;
use App\Models\Division;
use App\Models\Employee;
use App\Models\Shift;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class EmployeeResource extends Resource
{
    protected static ?string $model = Employee::class;

    protected static ?string $navigationIcon = 'heroicon-o-users';

    protected static ?string $navigationLabel = 'Employees';

    protected static ?string $navigationGroup = 'MANAJEMEN';

    protected static ?int $navigationSort = 3;

    protected static ?string $modelLabel = 'Employee';

    protected static ?string $pluralModelLabel = 'Employees';

    public static function canViewAny(): bool
    {
        return true;
    }

    public static function canView($record): bool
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
        return $form->schema([
            Forms\Components\TextInput::make('name')
                ->label('Nama')
                ->required(),

            Forms\Components\TextInput::make('email')
                ->label('Email')
                ->email()
                ->required()
                ->unique(ignoreRecord: true),

            Forms\Components\TextInput::make('phone')
                ->label('No. HP')
                ->tel(),

            Forms\Components\Textarea::make('address')
                ->label('Alamat')
                ->rows(3),

            Forms\Components\Select::make('division_id')
                ->label('Divisi')
                ->options(fn () => Division::query()->pluck('name', 'id'))
                ->searchable()
                ->required(),

            Forms\Components\Select::make('shift_id')
                ->label('Shift')
                ->options(fn () => Shift::query()->pluck('name', 'id'))
                ->searchable()
                ->required(),

            Forms\Components\DatePicker::make('join_date')
                ->label('Tanggal Bergabung'),

            Forms\Components\DatePicker::make('birth_date')
                ->label('Tanggal Lahir'),

            Forms\Components\Toggle::make('is_active')
                ->label('Aktif')
                ->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')
                    ->label('Nama')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('email')
                    ->label('Email')
                    ->searchable(),

                Tables\Columns\TextColumn::make('phone')
                    ->label('No. HP'),

                Tables\Columns\TextColumn::make('division.name')
                    ->label('Divisi')
                    ->badge(),

                Tables\Columns\TextColumn::make('shift.name')
                    ->label('Shift')
                    ->badge(),

                Tables\Columns\TextColumn::make('join_date')
                    ->label('Bergabung')
                    ->date(),

                Tables\Columns\TextColumn::make('birth_date')
                    ->label('Tanggal Lahir')
                    ->date(),

                Tables\Columns\IconColumn::make('is_active')
                    ->label('Aktif')
                    ->boolean(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('division_id')
                    ->label('Divisi')
                    ->options(fn () => Division::query()->pluck('name', 'id')),

                Tables\Filters\SelectFilter::make('shift_id')
                    ->label('Shift')
                    ->options(fn () => Shift::query()->pluck('name', 'id')),
            ])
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

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListEmployees::route('/'),
            'create' => Pages\CreateEmployee::route('/create'),
            'edit' => Pages\EditEmployee::route('/{record}/edit'),
        ];
    }
}
<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\AttendanceResource\Pages;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\User;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class AttendanceResource extends Resource
{
    protected static ?string $model = Attendance::class;

    protected static ?string $navigationIcon = 'heroicon-o-briefcase';

    protected static ?string $navigationLabel = 'Attendances';

    protected static ?string $navigationGroup = null;

    protected static ?int $navigationSort = 1;

    protected static ?string $modelLabel = 'Absensi';

    protected static ?string $pluralModelLabel = 'Absensi';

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
    return $form->schema([
        Forms\Components\Select::make('employee_id')
            ->label('Pegawai')
            ->options(fn () => Employee::query()->pluck('name', 'id'))
            ->searchable()
            ->required(),

        Forms\Components\Select::make('user_id')
            ->label('User')
            ->options(fn () => User::query()->pluck('name', 'id'))
            ->searchable()
            ->required(),

        Forms\Components\DateTimePicker::make('check_in')
            ->label('Check In'),

        Forms\Components\DateTimePicker::make('check_out')
            ->label('Check Out'),

        Forms\Components\Toggle::make('is_late')
            ->label('Terlambat')
            ->default(false),

        Forms\Components\FileUpload::make('photo')
            ->label('Foto Selfie')
            ->image()
            ->disk('public')
            ->directory('attendance-photos')
            ->visibility('public')
            ->imagePreviewHeight('120')
            ->columnSpanFull(),
    ]);
}

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\ImageColumn::make('photo')
                ->label('Foto')
                ->disk('public')
                ->circular(),

            Tables\Columns\TextColumn::make('employee.name')
                ->label('Pegawai')
                ->searchable()
                ->sortable(),

            Tables\Columns\TextColumn::make('status')
                ->label('Status')
                ->badge()
                ->colors([
                    'success' => 'hadir',
                    'warning' => 'terlambat',
                    'info' => 'izin',
                    'danger' => 'sakit',
                    'gray' => 'leave',
                ]),

            Tables\Columns\TextColumn::make('check_in')
                ->label('Check In')
                ->dateTime('d M Y H:i'),

            Tables\Columns\TextColumn::make('check_out')
                ->label('Check Out')
                ->dateTime('d M Y H:i'),

            Tables\Columns\TextColumn::make('late_duration')
                ->label('Telat')
                ->suffix(' menit'),

            Tables\Columns\TextColumn::make('work_duration')
                ->label('Durasi')
                ->suffix(' menit'),

            Tables\Columns\TextColumn::make('created_at')
                ->label('Tanggal')
                ->date('d M Y')
                ->sortable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('employee_id')
                    ->label('Pegawai')
                    ->options(Employee::query()->pluck('name', 'id')),

                Tables\Filters\TernaryFilter::make('is_late')
                    ->label('Terlambat'),
                Tables\Filters\SelectFilter::make('status')
                    ->label('Status')
                    ->options([
                        'hadir' => 'Hadir',
                        'terlambat' => 'Terlambat',
                        'leave' => 'Cuti',
                        'izin' => 'Izin',
                        'sakit' => 'Sakit',
    ]),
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

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListAttendances::route('/'),
            'create' => Pages\CreateAttendance::route('/create'),
            'edit' => Pages\EditAttendance::route('/{record}/edit'),
        ];
    }
}
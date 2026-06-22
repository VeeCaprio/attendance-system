<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\PermissionRequestResource\Pages;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\PermissionRequest;
use App\Models\User;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class PermissionRequestResource extends Resource
{
    protected static ?string $model = PermissionRequest::class;

    protected static ?string $navigationIcon = 'heroicon-o-heart';

    protected static ?string $navigationLabel = 'Izin & Sakit';

    protected static ?string $navigationGroup = 'MANAJEMEN';

    protected static ?int $navigationSort = 2;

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

    public static function getNavigationBadge(): ?string
    {
        $count = static::getModel()::where('status', 'pending')->count();

        return $count > 0 ? (string) $count : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'warning';
    }

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Select::make('user_id')
                ->label('User')
                ->options(fn () => User::query()->pluck('name', 'id'))
                ->searchable()
                ->required(),

            Forms\Components\Select::make('employee_id')
                ->label('Pegawai')
                ->options(fn () => Employee::query()->pluck('name', 'id'))
                ->searchable()
                ->required(),

            Forms\Components\Select::make('type')
                ->label('Tipe')
                ->options([
                    'izin' => 'Izin',
                    'sakit' => 'Sakit',
                ])
                ->required(),

            Forms\Components\DatePicker::make('date')
                ->label('Tanggal')
                ->required(),

            Forms\Components\Textarea::make('reason')
                ->label('Alasan')
                ->required()
                ->columnSpanFull(),

            Forms\Components\Select::make('status')
                ->label('Status')
                ->options([
                    'pending' => 'Pending',
                    'approved' => 'Approved',
                    'rejected' => 'Rejected',
                ])
                ->default('pending')
                ->required(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('employee.name')
                    ->label('Pegawai')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('user.name')
                    ->label('User')
                    ->searchable(),

                Tables\Columns\TextColumn::make('type')
                    ->label('Tipe')
                    ->badge()
                    ->colors([
                        'info' => 'izin',
                        'warning' => 'sakit',
                    ])
                    ->formatStateUsing(fn (string $state): string => ucfirst($state)),

                Tables\Columns\TextColumn::make('date')
                    ->label('Tanggal')
                    ->date('d M Y')
                    ->sortable(),

                Tables\Columns\TextColumn::make('reason')
                    ->label('Alasan')
                    ->limit(40),

                Tables\Columns\TextColumn::make('status')
                    ->label('Status')
                    ->badge()
                    ->colors([
                        'warning' => 'pending',
                        'success' => 'approved',
                        'danger' => 'rejected',
                    ]),

                Tables\Columns\TextColumn::make('created_at')
                    ->label('Diajukan')
                    ->dateTime('d M Y H:i')
                    ->sortable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('type')
                    ->label('Tipe')
                    ->options([
                        'izin' => 'Izin',
                        'sakit' => 'Sakit',
                    ]),

                Tables\Filters\SelectFilter::make('status')
                    ->label('Status')
                    ->options([
                        'pending' => 'Pending',
                        'approved' => 'Approved',
                        'rejected' => 'Rejected',
                    ]),
            ])
            ->actions([
                Tables\Actions\Action::make('approve')
                    ->label('Approve')
                    ->color('success')
                    ->icon('heroicon-o-check-circle')
                    ->visible(fn ($record) => $record->status === 'pending')
                    ->action(function ($record) {
                        $record->update([
                            'status' => 'approved',
                        ]);

                        Attendance::updateOrCreate(
                            [
                                'employee_id' => $record->employee_id,
                                'created_at' => $record->date,
                            ],
                            [
                                'user_id' => $record->user_id,
                                'shift_id' => $record->employee?->shift_id,
                                'check_in' => null,
                                'check_out' => null,
                                'status' => $record->type,
                                'is_late' => false,
                                'late_duration' => 0,
                                'work_duration' => 0,
                                'notes' => $record->reason,
                            ]
                        );
                    }),

                Tables\Actions\Action::make('reject')
                    ->label('Reject')
                    ->color('danger')
                    ->icon('heroicon-o-x-circle')
                    ->visible(fn ($record) => $record->status === 'pending')
                    ->action(function ($record) {
                        $record->update([
                            'status' => 'rejected',
                        ]);

                        Attendance::query()
                            ->where('employee_id', $record->employee_id)
                            ->whereDate('created_at', $record->date)
                            ->where('status', $record->type)
                            ->delete();
                    }),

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
            'index' => Pages\ListPermissionRequests::route('/'),
            'create' => Pages\CreatePermissionRequest::route('/create'),
            'edit' => Pages\EditPermissionRequest::route('/{record}/edit'),
        ];
    }
}
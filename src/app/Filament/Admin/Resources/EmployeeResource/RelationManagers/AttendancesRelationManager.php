<?php

namespace App\Filament\Admin\Resources\EmployeeResource\RelationManagers;

use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables;
use Filament\Tables\Table;

class AttendancesRelationManager extends RelationManager
{
    protected static string $relationship = 'attendances';

    protected static ?string $title = 'Riwayat Absensi';


    public function table(Table $table): Table
    {
        return $table
            ->recordTitleAttribute('id')

            ->columns([

                Tables\Columns\TextColumn::make('created_at')
                    ->label('Tanggal')
                    ->date('d M Y')
                    ->sortable(),


                Tables\Columns\TextColumn::make('shift.name')
                    ->label('Shift'),


                Tables\Columns\TextColumn::make('check_in')
                    ->label('Check In')
                    ->dateTime('H:i'),


                Tables\Columns\TextColumn::make('check_out')
                    ->label('Check Out')
                    ->dateTime('H:i'),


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


                Tables\Columns\TextColumn::make('work_duration')
                    ->label('Durasi')
                    ->formatStateUsing(function ($state) {

                        if (! $state) {
                            return '-';
                        }

                        $jam = floor($state / 60);
                        $menit = $state % 60;

                        return "{$jam} jam {$menit} menit";
                    }),

            ])

            ->defaultSort('created_at', 'desc')

            ->filters([])

            ->headerActions([])

            ->actions([])

            ->bulkActions([]);

    }
}
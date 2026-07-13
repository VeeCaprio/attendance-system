<?php

namespace App\Filament\Admin\Resources\EmployeeResource\RelationManagers;

use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables;
use Filament\Tables\Table;

class PermissionRequestsRelationManager extends RelationManager
{
    protected static string $relationship = 'permissionRequests';

    protected static ?string $title = 'Riwayat Izin & Sakit';


    public function table(Table $table): Table
    {
        return $table

            ->recordTitleAttribute('id')

            ->columns([


                Tables\Columns\TextColumn::make('date')
                    ->label('Tanggal')
                    ->date('d M Y')
                    ->sortable(),



                Tables\Columns\TextColumn::make('type')
                    ->label('Tipe')
                    ->badge()
                    ->colors([

                        'info' => 'izin',
                        'danger' => 'sakit',

                    ])
                    ->formatStateUsing(
                        fn ($state) => ucfirst($state)
                    ),



                Tables\Columns\TextColumn::make('reason')
                    ->label('Alasan')
                    ->limit(50),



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


            ->defaultSort('created_at', 'desc')


            ->filters([])


            ->headerActions([])


            ->actions([])


            ->bulkActions([]);

    }
}
<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\EmployeeResource\Pages;
use App\Filament\Admin\Resources\EmployeeResource\RelationManagers;
use App\Models\Employee;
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



    public static function form(Form $form): Form
    {
        return $form
            ->schema([


                Forms\Components\Select::make('user_id')
                    ->label('Akun User')
                    ->relationship('user', 'name')
                    ->searchable()
                    ->preload()
                    ->nullable(),



                Forms\Components\TextInput::make('name')
                    ->label('Nama')
                    ->required()
                    ->maxLength(255),



                Forms\Components\TextInput::make('email')
                    ->label('Email')
                    ->email()
                    ->required()
                    ->unique(ignoreRecord: true)
                    ->maxLength(255),



                Forms\Components\TextInput::make('phone')
                    ->label('No. HP')
                    ->tel()
                    ->maxLength(255)
                    ->nullable(),



                Forms\Components\Select::make('division_id')
                    ->label('Divisi')
                    ->relationship('division', 'name')
                    ->searchable()
                    ->preload()
                    ->required(),



                Forms\Components\Select::make('shift_id')
                    ->label('Shift')
                    ->relationship('shift', 'name')
                    ->searchable()
                    ->preload()
                    ->required(),



                Forms\Components\Textarea::make('address')
                    ->label('Alamat')
                    ->columnSpanFull(),



                Forms\Components\DatePicker::make('join_date')
                    ->label('Tanggal Bergabung'),



                Forms\Components\DatePicker::make('birth_date')
                    ->label('Tanggal Lahir'),



                Forms\Components\Toggle::make('is_active')
                    ->label('Aktif')
                    ->default(true)
                    ->required(),

            ]);
    }



    public static function table(Table $table): Table
    {
        return $table
            ->columns([


                Tables\Columns\TextColumn::make('user.name')
                    ->label('User')
                    ->searchable(),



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
                    ->date('d M Y'),



                Tables\Columns\IconColumn::make('is_active')
                    ->label('Aktif')
                    ->boolean(),

            ])

            ->filters([

                Tables\Filters\SelectFilter::make('division_id')
                    ->label('Divisi')
                    ->relationship('division', 'name'),


                Tables\Filters\SelectFilter::make('shift_id')
                    ->label('Shift')
                    ->relationship('shift', 'name'),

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
        return [

            RelationManagers\AttendancesRelationManager::class,

            RelationManagers\LeaveRequestsRelationManager::class,

            RelationManagers\PermissionRequestsRelationManager::class,

        ];
    }



    public static function getPages(): array
    {
        return [

            'index' => Pages\ListEmployees::route('/'),

            'create' => Pages\CreateEmployee::route('/create'),

            'view' => Pages\ViewEmployee::route('/{record}'),

            'edit' => Pages\EditEmployee::route('/{record}/edit'),

        ];
    }
}
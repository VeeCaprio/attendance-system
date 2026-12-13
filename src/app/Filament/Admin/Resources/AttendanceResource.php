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
use pxlrbt\FilamentExcel\Actions\Tables\ExportBulkAction;
use pxlrbt\FilamentExcel\Actions\Tables\ExportAction;
use pxlrbt\FilamentExcel\Exports\ExcelExport;

class AttendanceResource extends Resource
{
    protected static ?string $model = Attendance::class;

    protected static ?string $navigationIcon = 'heroicon-o-briefcase';

    protected static ?string $navigationLabel = 'Attendances';

    protected static ?string $navigationGroup = 'ABSENSI';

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
                ->relationship('employee', 'name')
                ->searchable()
                ->required(),


            Forms\Components\Select::make('user_id')
                ->label('User')
                ->relationship('user', 'name')
                ->searchable()
                ->required(),


            Forms\Components\Select::make('shift_id')
                ->label('Shift')
                ->relationship('shift', 'name')
                ->searchable(),


            Forms\Components\DateTimePicker::make('check_in')
                ->label('Check In'),


            Forms\Components\DateTimePicker::make('check_out')
                ->label('Check Out'),



            Forms\Components\Select::make('status')
                ->label('Status')
                ->options([
                    'hadir' => 'Hadir',
                    'terlambat' => 'Terlambat',
                    'izin' => 'Izin',
                    'sakit' => 'Sakit',
                    'leave' => 'Cuti',
                ])
                ->default('hadir')
                ->required(),



            Forms\Components\Toggle::make('is_late')
                ->label('Terlambat')
                ->default(false),



            Forms\Components\TextInput::make('late_duration')
                ->label('Durasi Telat (menit)')
                ->numeric()
                ->default(0),



            Forms\Components\TextInput::make('work_duration')
                ->label('Durasi Kerja (menit)')
                ->numeric(),



            Forms\Components\Textarea::make('notes')
                ->label('Catatan')
                ->columnSpanFull(),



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



                Tables\Columns\TextColumn::make('employee.division.name')
                    ->label('Divisi')
                    ->sortable(),



                Tables\Columns\TextColumn::make('shift.name')
                    ->label('Shift')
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
                    ])
                    ->formatStateUsing(
                        fn ($state) => ucfirst($state)
                    ),



                Tables\Columns\TextColumn::make('check_in')
                    ->label('Check In')
                    ->dateTime('d M Y H:i'),



                Tables\Columns\TextColumn::make('check_out')
                    ->label('Check Out')
                    ->dateTime('d M Y H:i'),



                Tables\Columns\TextColumn::make('late_duration')
                    ->label('Telat')
                    ->formatStateUsing(
                        fn ($state) =>
                        $state ? $state . ' menit' : '-'
                    ),



                Tables\Columns\TextColumn::make('work_duration')
                    ->label('Durasi Kerja')
                    ->formatStateUsing(
                        function ($state) {

                            if (! $state) {
                                return '-';
                            }

                            $jam = floor($state / 60);
                            $menit = $state % 60;

                            return "{$jam} jam {$menit} menit";
                        }
                    ),



                Tables\Columns\TextColumn::make('created_at')
                    ->label('Tanggal')
                    ->date('d M Y')
                    ->sortable(),


            ])



            ->filters([


                Tables\Filters\SelectFilter::make('employee_id')
                    ->label('Pegawai')
                    ->relationship('employee', 'name'),



                Tables\Filters\SelectFilter::make('status')
                    ->label('Status')
                    ->options([
                        'hadir' => 'Hadir',
                        'terlambat' => 'Terlambat',
                        'izin' => 'Izin',
                        'sakit' => 'Sakit',
                        'leave' => 'Cuti',
                    ]),



                Tables\Filters\TernaryFilter::make('is_late')
                    ->label('Terlambat'),


            ])



            ->headerActions([


                ExportAction::make('export_excel')
                    ->label('Export Excel')
                    ->icon('heroicon-o-arrow-down-tray')
                    ->exports([
                        ExcelExport::make()
                            ->fromTable(),
                    ]),


                Tables\Actions\Action::make('export_pdf')
                    ->label('Export PDF')
                    ->icon('heroicon-o-document-arrow-down')
                    ->url(fn () => route('attendance.report.pdf'))
                    ->openUrlInNewTab(),


            ])



            ->actions([

                Tables\Actions\ViewAction::make(),

                Tables\Actions\EditAction::make(),

                Tables\Actions\DeleteAction::make(),

            ])



            ->bulkActions([

                Tables\Actions\BulkActionGroup::make([

                    ExportBulkAction::make(),

                    Tables\Actions\DeleteBulkAction::make(),

                ]),

            ]);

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
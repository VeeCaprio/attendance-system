<?php

namespace App\Filament\Admin\Pages;

use App\Models\OfficeSetting;
use Filament\Forms;
use Filament\Forms\Concerns\InteractsWithForms;
use Filament\Forms\Contracts\HasForms;
use Filament\Forms\Form;
use Filament\Forms\Get;
use Filament\Notifications\Notification;
use Filament\Pages\Page;

class ManageOfficeSettings extends Page implements HasForms
{
    use InteractsWithForms;

    protected static ?string $navigationIcon = 'heroicon-o-map-pin';

    protected static ?string $navigationLabel = 'Lokasi Kantor';

    protected static ?string $navigationGroup = 'PENGATURAN';

    protected static ?int $navigationSort = 1;

    protected static ?string $title = 'Pengaturan Lokasi Kantor';

    protected static string $view = 'filament.admin.pages.manage-office-settings';

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public function mount(): void
    {
        $this->form->fill(OfficeSetting::current()->toArray());
    }

    public function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\Section::make('Identitas Kantor')
                    ->description('Nama dan alamat ini digunakan sebagai informasi lokasi absensi.')
                    ->schema([
                        Forms\Components\TextInput::make('name')
                            ->label('Nama Kantor')
                            ->required()
                            ->maxLength(255),
                        Forms\Components\Textarea::make('address')
                            ->label('Alamat Kantor')
                            ->rows(3)
                            ->columnSpanFull(),
                    ])
                    ->columns(1),

                Forms\Components\Section::make('Titik Pusat dan Radius')
                    ->description('Isi koordinat kantor. Karyawan hanya dapat absen di dalam radius bila validasi lokasi diaktifkan.')
                    ->schema([
                        Forms\Components\TextInput::make('latitude')
                            ->label('Latitude')
                            ->numeric()
                            ->step('any')
                            ->minValue(-90)
                            ->maxValue(90)
                            ->required(fn (Get $get): bool => (bool) $get('enforce_geofence'))
                            ->helperText('Contoh: -6.20000000'),
                        Forms\Components\TextInput::make('longitude')
                            ->label('Longitude')
                            ->numeric()
                            ->step('any')
                            ->minValue(-180)
                            ->maxValue(180)
                            ->required(fn (Get $get): bool => (bool) $get('enforce_geofence'))
                            ->helperText('Contoh: 106.81666670'),
                        Forms\Components\TextInput::make('radius_meters')
                            ->label('Radius Absensi (meter)')
                            ->numeric()
                            ->integer()
                            ->minValue(10)
                            ->maxValue(5000)
                            ->default(100)
                            ->required()
                            ->helperText('Rekomendasi 50-200 meter agar toleransi GPS tetap wajar.'),
                        Forms\Components\TextInput::make('max_accuracy_meters')
                            ->label('Batas Akurasi GPS (meter)')
                            ->numeric()
                            ->integer()
                            ->minValue(10)
                            ->maxValue(1000)
                            ->default(100)
                            ->required()
                            ->helperText('Jika akurasi GPS lebih buruk dari nilai ini, absensi ditolak.'),
                        Forms\Components\Toggle::make('enforce_geofence')
                            ->label('Wajibkan absensi di dalam area kantor')
                            ->helperText('Aktifkan setelah koordinat dan radius dipastikan benar.')
                            ->default(false)
                            ->columnSpanFull(),
                    ])
                    ->columns(2),
            ])
            ->statePath('data');
    }

    public function save(): void
    {
        $data = $this->form->getState();
        $settings = OfficeSetting::current();

        if ((bool) ($data['enforce_geofence'] ?? false)
            && (blank($data['latitude'] ?? null) || blank($data['longitude'] ?? null))) {
            Notification::make()
                ->title('Koordinat kantor belum lengkap')
                ->body('Isi latitude dan longitude sebelum mengaktifkan validasi area.')
                ->danger()
                ->send();

            return;
        }

        $settings->fill($data);
        $settings->save();

        $this->form->fill($settings->fresh()->toArray());

        Notification::make()
            ->title('Pengaturan lokasi disimpan')
            ->body('Koordinat dan radius absensi kantor sudah diperbarui.')
            ->success()
            ->send();
    }

    public function getMapUrlProperty(): ?string
    {
        $settings = OfficeSetting::current();
        if ($settings->latitude === null || $settings->longitude === null) {
            return null;
        }

        return 'https://www.google.com/maps/search/?api=1&query='
            . $settings->latitude . ',' . $settings->longitude;
    }
}

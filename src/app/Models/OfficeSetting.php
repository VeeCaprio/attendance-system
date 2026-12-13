<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OfficeSetting extends Model
{
    protected $fillable = [
        'name',
        'address',
        'latitude',
        'longitude',
        'radius_meters',
        'max_accuracy_meters',
        'enforce_geofence',
    ];

    protected $casts = [
        'latitude' => 'float',
        'longitude' => 'float',
        'radius_meters' => 'integer',
        'max_accuracy_meters' => 'integer',
        'enforce_geofence' => 'boolean',
    ];

    /**
     * Pengaturan kantor aktif. Sistem memakai satu baris konfigurasi agar
     * koordinat dan radius selalu konsisten untuk seluruh karyawan.
     */
    public static function current(): self
    {
        return static::query()->firstOrCreate([], [
            'name' => 'Kantor Pusat',
            'radius_meters' => 100,
            'max_accuracy_meters' => 100,
            'enforce_geofence' => false,
        ]);
    }
}

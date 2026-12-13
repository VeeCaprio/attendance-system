<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Spatie\Activitylog\Traits\LogsActivity;
use Spatie\Activitylog\LogOptions;

class Attendance extends Model
{
    use LogsActivity;

    protected $fillable = [
        'user_id',
        'employee_id',
        'shift_id',
        'check_in',
        'check_out',
        'status',
        'is_late',
        'late_duration',
        'work_duration',
        'notes',
        'photo',
        'check_out_photo',
        'check_in_latitude',
        'check_in_longitude',
        'check_in_accuracy',
        'check_in_distance',
        'check_in_mocked',
        'check_out_latitude',
        'check_out_longitude',
        'check_out_accuracy',
        'check_out_distance',
        'check_out_mocked',
    ];

    /**
     * Kolom `date` sudah dihapus oleh migration
     * 2026_05_17_102410_add_is_late_to_attendances_table.
     * Tetap diekspos ke API agar kontrak mobile tidak berubah.
     */
    protected $appends = [
        'date',
    ];

    protected $casts = [
        'check_in' => 'datetime',
        'check_out' => 'datetime',
        'is_late' => 'boolean',
        'check_in_mocked' => 'boolean',
        'check_out_mocked' => 'boolean',
        'check_in_latitude' => 'float',
        'check_in_longitude' => 'float',
        'check_in_accuracy' => 'float',
        'check_in_distance' => 'float',
        'check_out_latitude' => 'float',
        'check_out_longitude' => 'float',
        'check_out_accuracy' => 'float',
        'check_out_distance' => 'float',
    ];

    protected function date(): Attribute
    {
        return Attribute::make(
            get: fn () => $this->check_in?->toDateString(),
        );
    }


    /**
     * Activity Log Configuration
     */
    public function getActivitylogOptions(): LogOptions
{
    return LogOptions::defaults()
        ->logOnly([
            'status',
            'check_in',
            'check_out',
            'is_late',
            'late_duration',
            'work_duration',
        ])
        ->logOnlyDirty()
        ->dontSubmitEmptyLogs();
}


    // Relasi ke Employee
    public function employee(): BelongsTo
    {
        return $this->belongsTo(Employee::class);
    }


    // Relasi ke Shift
    public function shift(): BelongsTo
    {
        return $this->belongsTo(Shift::class);
    }


    // Relasi ke User
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
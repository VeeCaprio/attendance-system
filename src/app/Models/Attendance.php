<?php

namespace App\Models;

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
    ];

    protected $casts = [
        'date' => 'date',
        'check_in' => 'datetime',
        'check_out' => 'datetime',
        'is_late' => 'boolean',
    ];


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
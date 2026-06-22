<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Attendance extends Model
{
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

    // 🔗 RELASI KE EMPLOYEE
    public function employee(): BelongsTo
    {
        return $this->belongsTo(Employee::class);
    }

    // 🔥 RELASI KE SHIFT (WAJIB UNTUK HISTORY)
    public function shift(): BelongsTo
    {
        return $this->belongsTo(Shift::class);
    }
        public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
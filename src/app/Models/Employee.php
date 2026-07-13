<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Spatie\Activitylog\Traits\LogsActivity;
use Spatie\Activitylog\LogOptions;

class Employee extends Model
{
    use LogsActivity;


    protected $fillable = [
        'user_id',
        'division_id',
        'shift_id',
        'name',
        'email',
        'phone',
        'address',
        'join_date',
        'birth_date',
        'is_active',
    ];


    protected $casts = [
        'join_date' => 'date',
        'birth_date' => 'date',
        'is_active' => 'boolean',
    ];



    public function getActivitylogOptions(): LogOptions
    {
        return LogOptions::defaults()
            ->logOnly([
                'name',
                'email',
                'division_id',
                'shift_id',
                'is_active',
            ])
            ->logOnlyDirty()
            ->dontSubmitEmptyLogs();
    }



    /**
     * Relasi ke Division
     */
    public function division()
    {
        return $this->belongsTo(Division::class);
    }



    /**
     * Relasi ke Shift
     */
    public function shift()
    {
        return $this->belongsTo(Shift::class);
    }



    /**
     * Relasi ke Attendance
     */
    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }



    /**
     * Relasi ke User Account
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }



    /**
     * Relasi ke Leave Request / Cuti
     */
    public function leaveRequests()
    {
        return $this->hasMany(LeaveRequest::class);
    }



    /**
     * Relasi ke Permission Request / Izin Sakit
     */
    public function permissionRequests()
    {
        return $this->hasMany(PermissionRequest::class);
    }
}
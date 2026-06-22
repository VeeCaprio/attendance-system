<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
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

    public function division()
    {
        return $this->belongsTo(Division::class);
    }

    public function shift()
    {
        return $this->belongsTo(Shift::class);
    }

    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
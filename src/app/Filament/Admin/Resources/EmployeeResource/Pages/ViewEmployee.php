<?php

namespace App\Filament\Admin\Resources\EmployeeResource\Pages;

use App\Filament\Admin\Resources\EmployeeResource;
use App\Models\Attendance;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use Filament\Infolists;
use Filament\Infolists\Infolist;
use Filament\Resources\Pages\ViewRecord;

class ViewEmployee extends ViewRecord
{
    protected static string $resource = EmployeeResource::class;


    public function infolist(Infolist $infolist): Infolist
    {
        $employee = $this->record;


        $attendanceCount = Attendance::query()
            ->where('employee_id', $employee->id)
            ->whereMonth('created_at', now()->month)
            ->whereYear('created_at', now()->year)
            ->whereIn('status', [
                'hadir',
                'terlambat',
            ])
            ->count();


        $lateCount = Attendance::query()
            ->where('employee_id', $employee->id)
            ->where('status', 'terlambat')
            ->whereMonth('created_at', now()->month)
            ->whereYear('created_at', now()->year)
            ->count();


        $leaveCount = LeaveRequest::query()
            ->where('employee_id', $employee->id)
            ->where('status', 'approved')
            ->count();


        $permissionCount = PermissionRequest::query()
            ->where('employee_id', $employee->id)
            ->where('status', 'approved')
            ->count();



        return $infolist

            ->schema([


                Infolists\Components\Section::make('Data Pegawai')
                    ->schema([

                        Infolists\Components\TextEntry::make('name')
                            ->label('Nama'),

                        Infolists\Components\TextEntry::make('email')
                            ->label('Email'),


                        Infolists\Components\TextEntry::make('division.name')
                            ->label('Divisi'),


                        Infolists\Components\TextEntry::make('shift.name')
                            ->label('Shift'),


                        Infolists\Components\IconEntry::make('is_active')
                            ->label('Status')
                            ->boolean(),

                    ])
                    ->columns(2),



                Infolists\Components\Section::make('Statistik Bulan Ini')
                    ->schema([


                        Infolists\Components\TextEntry::make('attendance_total')
                            ->label('Hadir')
                            ->state($attendanceCount),


                        Infolists\Components\TextEntry::make('late_total')
                            ->label('Terlambat')
                            ->state($lateCount),


                        Infolists\Components\TextEntry::make('leave_total')
                            ->label('Cuti')
                            ->state($leaveCount),


                        Infolists\Components\TextEntry::make('permission_total')
                            ->label('Izin / Sakit')
                            ->state($permissionCount),

                    ])
                    ->columns(4),


            ]);
    }
}
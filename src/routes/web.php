<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AttendanceController;
use App\Http\Controllers\EmployeeController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\UserLeaveRequestController;
use App\Http\Controllers\UserPermissionRequestController;

Route::get('/', function () {
    return auth()->check() ? redirect('/absen') : redirect('/login');
});

Route::middleware('auth')->group(function () {
    Route::get('/absen', [AttendanceController::class, 'index'])->name('absen');

    Route::post('/check-in', [AttendanceController::class, 'checkIn'])->name('check.in');
    Route::post('/check-out', [AttendanceController::class, 'checkOut'])->name('check.out');

    Route::get('/history', [AttendanceController::class, 'history'])->name('attendance.history');

    Route::get('/employees', [EmployeeController::class, 'index'])->name('employees.index');

    Route::get('/cuti', [UserLeaveRequestController::class, 'create'])->name('user.leave.create');
    Route::post('/cuti', [UserLeaveRequestController::class, 'store'])->name('user.leave.store');

    Route::get('/izin-sakit', [UserPermissionRequestController::class, 'create'])->name('user.permission.create');
    Route::post('/izin-sakit', [UserPermissionRequestController::class, 'store'])->name('user.permission.store');

    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');

    Route::get('/riwayat-cuti', [UserLeaveRequestController::class, 'history'])
    ->name('user.leave.history');

    Route::get('/riwayat-izin', [UserPermissionRequestController::class, 'history'])
    ->name('user.permission.history');
});

/*
| Public
|--------------------------------------------------------------------------
*/
Route::get('/', function () {
    return auth()->check() ? redirect('/absen') : redirect('/login');
});

/*
|--------------------------------------------------------------------------
| Authenticated Routes
|--------------------------------------------------------------------------
*/
Route::middleware('auth')->group(function () {

    // ✅ Dashboard Absensi
    Route::get('/absen', [AttendanceController::class, 'index'])->name('absen');

    // ✅ Check In & Out
    Route::post('/check-in', [AttendanceController::class, 'checkIn'])->name('check.in');
    Route::post('/check-out', [AttendanceController::class, 'checkOut'])->name('check.out');

    // ✅ History
    Route::get('/history', [AttendanceController::class, 'history'])->name('attendance.history');

    // ✅ Employees
    Route::get('/employees', [EmployeeController::class, 'index'])->name('employees.index');

    // ✅ Profile
    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');
});

require __DIR__.'/auth.php';
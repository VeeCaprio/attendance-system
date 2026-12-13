<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ApiCrudController;
use App\Http\Controllers\Api\AttendanceReportController;
use App\Http\Controllers\Api\Mobile\DashboardController;
use App\Http\Controllers\Api\Mobile\AttendanceController;
use App\Http\Controllers\Api\Mobile\LeaveRequestController;
use App\Http\Controllers\Api\Mobile\PermissionRequestController;
use App\Http\Controllers\Api\Mobile\AnnouncementController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Mobile Auth Routes - /api/mobile/v1/auth
|--------------------------------------------------------------------------
*/
Route::prefix('mobile/v1/auth')->group(function () {
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');
    Route::get('/me', [AuthController::class, 'me'])->middleware('auth:sanctum');
});

/*
|--------------------------------------------------------------------------
| Mobile API Routes - /api/mobile/v1
| Butuh auth:sanctum (Bearer token per user)
|--------------------------------------------------------------------------
*/
Route::prefix('mobile/v1')->middleware('auth:sanctum')->group(function () {
    // Dashboard
    Route::get('/dashboard', [DashboardController::class, 'index']);
    Route::get('/attendances/today', [AttendanceController::class, 'today']);

    // Attendances
    Route::get('/attendances', [AttendanceController::class, 'index']);
    Route::post('/attendances/check-in', [AttendanceController::class, 'checkIn']);
    Route::post('/attendances/check-out', [AttendanceController::class, 'checkOut']);
    Route::get('/attendances/{attendance}', [AttendanceController::class, 'show']);

    // Leave Requests
    Route::get('/leave-requests', [LeaveRequestController::class, 'index']);
    Route::post('/leave-requests', [LeaveRequestController::class, 'store']);
    Route::get('/leave-requests/{leaveRequest}', [LeaveRequestController::class, 'show']);

    // Permission Requests
    Route::get('/permission-requests', [PermissionRequestController::class, 'index']);
    Route::post('/permission-requests', [PermissionRequestController::class, 'store']);
    Route::get('/permission-requests/{permissionRequest}', [PermissionRequestController::class, 'show']);

    // Announcements
    Route::get('/announcements', [AnnouncementController::class, 'index']);
    Route::get('/announcements/{announcement}', [AnnouncementController::class, 'show']);
});

/*
|--------------------------------------------------------------------------
| External API Routes - /api/v1 (butuh X-API-KEY)
|--------------------------------------------------------------------------
*/
Route::prefix('v1')->middleware('api.key')->group(function () {
    Route::get('/employees', [ApiCrudController::class, 'employees']);
    Route::post('/employees', [ApiCrudController::class, 'storeEmployee']);

    Route::get('/attendances', [ApiCrudController::class, 'attendances']);
    Route::post('/attendances', [ApiCrudController::class, 'storeAttendance']);

    Route::get('/leave-requests', [ApiCrudController::class, 'leaveRequests']);
    Route::post('/leave-requests', [ApiCrudController::class, 'storeLeaveRequest']);

    Route::get('/permission-requests', [ApiCrudController::class, 'permissionRequests']);
    Route::post('/permission-requests', [ApiCrudController::class, 'storePermissionRequest']);

    Route::get('/employees/{employee}', [ApiCrudController::class, 'showEmployee']);
    Route::put('/employees/{employee}', [ApiCrudController::class, 'updateEmployee']);
    Route::delete('/employees/{employee}', [ApiCrudController::class, 'deleteEmployee']);

    Route::get('/attendances/{attendance}', [ApiCrudController::class, 'showAttendance']);
    Route::put('/attendances/{attendance}', [ApiCrudController::class, 'updateAttendance']);
    Route::delete('/attendances/{attendance}', [ApiCrudController::class, 'deleteAttendance']);

    Route::get('/leave-requests/{leaveRequest}', [ApiCrudController::class, 'showLeaveRequest']);
    Route::put('/leave-requests/{leaveRequest}', [ApiCrudController::class, 'updateLeaveRequest']);
    Route::delete('/leave-requests/{leaveRequest}', [ApiCrudController::class, 'deleteLeaveRequest']);

    Route::get('/permission-requests/{permissionRequest}', [ApiCrudController::class, 'showPermissionRequest']);
    Route::put('/permission-requests/{permissionRequest}', [ApiCrudController::class, 'updatePermissionRequest']);
    Route::delete('/permission-requests/{permissionRequest}', [ApiCrudController::class, 'deletePermissionRequest']);

    Route::get('/reports/attendance', [AttendanceReportController::class, 'index']);
});

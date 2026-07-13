<?php

use App\Http\Controllers\Api\ApiCrudController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AttendanceReportController;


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
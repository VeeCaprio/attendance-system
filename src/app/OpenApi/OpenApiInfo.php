<?php

namespace App\OpenApi;

use OpenApi\Annotations as OA;

/**
 * @OA\Info(
 *     title="AttendanceSys API",
 *     version="1.0.0",
 *     description="REST API untuk Sistem Absensi Kantor Digital Berbasis Web"
 * )
 *
 * @OA\Server(
 *     url="https://absensi.test",
 *     description="Local Development Server"
 * )
 *
 * @OA\SecurityScheme(
 *     securityScheme="ApiKeyAuth",
 *     type="apiKey",
 *     in="header",
 *     name="X-API-KEY"
 * )
 */
class OpenApiInfo
{
}

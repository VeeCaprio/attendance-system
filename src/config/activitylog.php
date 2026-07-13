<?php

return [

    /*
     * Enable activity logging.
     */
    'enabled' => true,

    /*
     * Database table name.
     */
    'table_name' => 'activity_log',

    /*
     * Database connection.
     */
    'database_connection' => env('DB_CONNECTION', 'mysql'),

    /*
     * Default log name.
     */
    'default_log_name' => 'default',

    /*
     * Activity model.
     */
    'activity_model' => \Spatie\Activitylog\Models\Activity::class,

];
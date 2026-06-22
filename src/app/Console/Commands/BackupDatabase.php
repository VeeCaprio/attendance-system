<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Symfony\Component\Process\Process;

class BackupDatabase extends Command
{
    protected $signature = 'db:backup';

    protected $description = 'Backup database MariaDB ke file SQL';

    public function handle(): int
    {
     
    $filename = 'backup_absensi_' . now()->format('Ymd_His') . '.sql';

    $command = sprintf(
        'docker compose exec -T db mysqldump -uroot -pp455w0rd absensi > %s',
        base_path($filename)
    );

    exec($command, $output, $result);

    if ($result !== 0) {
        $this->error('Backup gagal.');

        return self::FAILURE;
    }

    $this->info('Backup berhasil: ' . $filename);

    return self::SUCCESS;
}
    }

<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Announcement;
use Filament\Widgets\Widget;

class AnnouncementWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.announcement-widget';

    protected int|string|array $columnSpan = 'full';

    protected function getViewData(): array
    {
        return [
            'announcements' => Announcement::query()
                ->latest()
                ->limit(3)
                ->get(),
        ];
    }
}
<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\BorrowOrderItem;
use App\Notifications\ReturnDateReminderNotification;
use Carbon\Carbon;

class SendReturnReminders extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'app:send-return-reminders';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'sending notifications for borrowers to remind them about the remaining time to return the book';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $today = Carbon::today();

        $items = BorrowOrderItem::with(['book', 'order.user'])
                ->whereHas('order', function($query) {
                    $query->whereeIn('status', ['shipped', 'recieved']);
                })
                ->whereDate('return_date', '>=', $today)
                ->get();
        
        foreach ($items as $item) {
            $daysLeft = (int) $today->diffInDays(Carbon::parse($item->return_date), false);

            if(in_array($daysLeft, [0, 1, 2, 3], true)) {
                $item->order->user->notify(new ReturnDateReminderNotification($item, $daysLeft));
            }
        }
        
        $this->info('reminding notification was sent successfully');
        
        return self::SUCCESS;
    }
}

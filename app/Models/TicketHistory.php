<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TicketHistory extends Model
{
    use HasFactory;

    protected $fillable = [
        'ticket_id',
        'status',
        'note',
    ];

    public function ticket()
    {
        return $this->belongsTo(Ticket::class);
    }
}
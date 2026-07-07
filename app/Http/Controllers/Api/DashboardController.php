<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Ticket;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function stats(Request $request)
    {
        $user = $request->user();

        $query = Ticket::query();

        if ($user->role === 'user') {
            $query->where('user_id', $user->id);
        } elseif ($user->role === 'helpdesk') {
            $query->where('assigned_to', $user->id);
        }
        // admin: tanpa filter, lihat semua

        // clone query supaya masing-masing hitungan independen
        $total = (clone $query)->count();
        $open = (clone $query)->where('status', 'open')->count();
        $assigned = (clone $query)->where('status', 'assigned')->count();
        $inProgress = (clone $query)->where('status', 'in_progress')->count();
        $closed = (clone $query)->where('status', 'closed')->count();

        return response()->json([
            'total_tiket' => $total,
            'open_tiket' => $open,
            'assigned_tiket' => $assigned,
            'in_progress_tiket' => $inProgress,
            'closed_tiket' => $closed,
        ]);
    }
}
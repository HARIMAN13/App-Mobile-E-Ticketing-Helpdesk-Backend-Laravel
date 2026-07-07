<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Ticket;
use App\Models\TicketHistory;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Storage;

class TicketController extends Controller
{
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'category' => 'nullable|in:hardware,software,jaringan,akun,lainnya',
            'priority' => 'nullable|in:rendah,sedang,tinggi,mendesak',
            'attachment' => 'nullable|file|max:5120',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $path = null;
        if ($request->hasFile('attachment')) {
            $path = $request->file('attachment')->store('tickets', 'public');
        }

        $ticket = Ticket::create([
            'title' => $request->title,
            'description' => $request->description,
            'category' => $request->category ?? 'lainnya',
            'priority' => $request->priority ?? 'sedang',
            'status' => 'open',
            'user_id' => $request->user()->id,
            'attachment' => $path,
        ]);

        TicketHistory::create([
            'ticket_id' => $ticket->id,
            'status' => 'open',
            'note' => 'Tiket dibuat',
        ]);

        return response()->json([
            'message' => 'Tiket berhasil dibuat',
            'ticket' => $ticket,
        ], 201);
    }

    public function index(Request $request)
    {
        $user = $request->user();

        $query = Ticket::with(['user', 'assignedHelpdesk']);

        if ($user->role === 'user') {
            $query->where('user_id', $user->id);
        } elseif ($user->role === 'helpdesk') {
            $query->where('assigned_to', $user->id);
        }

        $tickets = $query->latest()->get();

        return response()->json($tickets);
    }

    public function show(Request $request, Ticket $ticket)
    {
        $user = $request->user();

        if ($user->role === 'user' && $ticket->user_id !== $user->id) {
            return response()->json(['message' => 'Tidak memiliki akses ke tiket ini'], 403);
        }
        if ($user->role === 'helpdesk' && $ticket->assigned_to !== $user->id) {
            return response()->json(['message' => 'Tidak memiliki akses ke tiket ini'], 403);
        }

        $ticket->load(['user', 'assignedHelpdesk', 'comments.user', 'histories']);

        return response()->json($ticket);
    }

    public function assign(Request $request, Ticket $ticket)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Hanya admin yang bisa menugaskan tiket'], 403);
        }

        $validator = Validator::make($request->all(), [
            'helpdesk_id' => 'required|exists:users,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $ticket->update([
            'assigned_to' => $request->helpdesk_id,
            'status' => 'assigned',
        ]);

        TicketHistory::create([
            'ticket_id' => $ticket->id,
            'status' => 'assigned',
            'note' => 'Tiket ditugaskan ke helpdesk',
        ]);

        Notification::create([
            'user_id' => $request->helpdesk_id,
            'title' => 'Tiket Baru Ditugaskan',
            'message' => "Anda ditugaskan menangani tiket: {$ticket->title}",
        ]);

        return response()->json([
            'message' => 'Tiket berhasil ditugaskan',
            'ticket' => $ticket,
        ]);
    }

    public function updateStatus(Request $request, Ticket $ticket)
    {
        $user = $request->user();

        if (! in_array($user->role, ['helpdesk', 'admin'])) {
            return response()->json(['message' => 'Tidak memiliki akses'], 403);
        }

        $validator = Validator::make($request->all(), [
            'status' => 'required|in:open,assigned,in_progress,closed',
            'note' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $ticket->update(['status' => $request->status]);

        TicketHistory::create([
            'ticket_id' => $ticket->id,
            'status' => $request->status,
            'note' => $request->note ?? 'Status diperbarui',
        ]);

        Notification::create([
            'user_id' => $ticket->user_id,
            'title' => 'Status Tiket Diperbarui',
            'message' => "Tiket \"{$ticket->title}\" sekarang berstatus: {$request->status}",
        ]);

        return response()->json([
            'message' => 'Status tiket berhasil diperbarui',
            'ticket' => $ticket,
        ]);
    }

    public function destroy(Request $request, Ticket $ticket)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Hanya admin yang bisa menghapus tiket'], 403);
        }

        $ticket->delete();

        return response()->json(['message' => 'Tiket berhasil dihapus']);
    }

    public function attachment(Ticket $ticket)
    {
        if (!$ticket->attachment || !Storage::disk('public')->exists($ticket->attachment)) {
            abort(404);
        }

        return Storage::disk('public')->response($ticket->attachment);
    }
}

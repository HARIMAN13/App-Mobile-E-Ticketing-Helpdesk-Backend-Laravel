<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DemoAccountSeeder extends Seeder
{
    /**
     * Seed demo accounts for testing.
     */
    public function run(): void
    {
        $accounts = [
            [
                'name' => 'Rafi Hariman',
                'email' => 'admin@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin',
                'is_active' => true,
            ],
            [
                'name' => 'Rafi Hariman',
                'email' => 'user@mail.com',
                'password' => Hash::make('password'),
                'role' => 'user',
                'is_active' => true,
            ],
            [
                'name' => 'Rafi Hariman',
                'email' => 'helpdesk@mail.com',
                'password' => Hash::make('password'),
                'role' => 'helpdesk',
                'is_active' => true,
            ],
        ];

        foreach ($accounts as $account) {
            User::updateOrCreate(
                ['email' => $account['email']],
                $account
            );
        }
    }
}

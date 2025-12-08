<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Spatie\Permission\Models\Role;

class UserRolePermissionSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $user1 = User::create([
            'name' => 'admin',
            'email' => 'admin@sample.com',
            'password' => Hash::make('Pass@123')
        ]);
        $user2 = User::create([
            'name' => 'user',
            'email' => 'user@sample.com',
            'password'  => Hash::make('Pass@123')
        ]);

        $user1->assignRole('admin');
        $user2->assignRole('user');

        $adminRole = Role::findByName('admin');
        $adminRole->givePermissionTo(['view course','edit course','create course','delete course', 'dashboard', 'profile']);

        $userRole = Role::findByName('user');
        $userRole->givePermissionTo(['view course','profile']);
    }
}

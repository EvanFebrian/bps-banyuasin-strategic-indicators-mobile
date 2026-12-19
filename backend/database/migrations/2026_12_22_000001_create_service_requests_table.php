<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('service_requests', function (Blueprint $table): void {
            $table->id();
            $table->string('ticket_code')->unique();
            $table->string('type'); // audiensi | permohonan_data
            $table->string('full_name');
            $table->string('email');
            $table->string('phone');
            $table->string('institution')->nullable();
            $table->string('subject');
            $table->text('description');
            $table->date('preferred_date')->nullable();
            $table->string('status')->default('pending');
            $table->text('admin_notes')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('service_requests');
    }
};

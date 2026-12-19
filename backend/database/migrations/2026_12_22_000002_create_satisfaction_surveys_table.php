<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('satisfaction_surveys', function (Blueprint $table): void {
            $table->id();
            $table->string('respondent_name')->nullable();
            $table->string('respondent_email')->nullable();
            $table->string('service_used');
            $table->unsignedTinyInteger('rating_overall');
            $table->unsignedTinyInteger('rating_data_quality');
            $table->unsignedTinyInteger('rating_service_speed');
            $table->unsignedTinyInteger('rating_ease_of_access');
            $table->text('feedback')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('satisfaction_surveys');
    }
};

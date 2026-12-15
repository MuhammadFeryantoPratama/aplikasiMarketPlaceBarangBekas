<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class CreateMlScanResultsTable extends Migration
{
    public function up(): void
    {
        $this->forge->addField([
            'id' => [
                'type'           => 'INT',
                'constraint'     => 11,
                'unsigned'       => true,
                'auto_increment' => true,
            ],
            'user_id' => [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
            ],
            'feature_type' => [
                'type'       => 'VARCHAR',
                'constraint' => 40,
            ],
            'summary' => [
                'type'       => 'VARCHAR',
                'constraint' => 255,
            ],
            'confidence' => [
                'type'       => 'DECIMAL',
                'constraint' => '4,2',
                'default'    => 0.90,
            ],
            'tags' => [
                'type' => 'TEXT',
                'null' => true,
            ],
            'created_at' => [
                'type' => 'DATETIME',
                'null' => true,
            ],
        ]);

        $this->forge->addKey('id', true);
        $this->forge->addKey('user_id');
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('ml_scan_results', true);
    }

    public function down(): void
    {
        $this->forge->dropTable('ml_scan_results', true);
    }
}

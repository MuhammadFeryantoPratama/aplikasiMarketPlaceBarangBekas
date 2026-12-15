<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class AddModerationAndScanFeedbackColumns extends Migration
{
    public function up(): void
    {
        if (! $this->db->fieldExists('flags', 'products')) {
            $this->forge->addColumn('products', [
                'flags' => [
                    'type'  => 'TEXT',
                    'null'  => true,
                    'after' => 'tags',
                ],
            ]);
        }

        $scanColumns = [];
        if (! $this->db->fieldExists('product_id', 'ml_scan_results')) {
            $scanColumns['product_id'] = [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
                'null'       => true,
                'after'      => 'user_id',
            ];
        }
        if (! $this->db->fieldExists('raw_result', 'ml_scan_results')) {
            $scanColumns['raw_result'] = [
                'type'  => 'TEXT',
                'null'  => true,
                'after' => 'tags',
            ];
        }
        if (! $this->db->fieldExists('processed_result', 'ml_scan_results')) {
            $scanColumns['processed_result'] = [
                'type'  => 'TEXT',
                'null'  => true,
                'after' => 'raw_result',
            ];
        }
        if (! $this->db->fieldExists('accepted', 'ml_scan_results')) {
            $scanColumns['accepted'] = [
                'type'       => 'TINYINT',
                'constraint' => 1,
                'null'       => true,
                'after'      => 'processed_result',
            ];
        }
        if (! $this->db->fieldExists('corrected_category_id', 'ml_scan_results')) {
            $scanColumns['corrected_category_id'] = [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
                'null'       => true,
                'after'      => 'accepted',
            ];
        }

        if ($scanColumns !== []) {
            $this->forge->addColumn('ml_scan_results', $scanColumns);
        }
    }

    public function down(): void
    {
        if ($this->db->fieldExists('flags', 'products')) {
            $this->forge->dropColumn('products', 'flags');
        }
        foreach (['corrected_category_id', 'accepted', 'processed_result', 'raw_result', 'product_id'] as $col) {
            if ($this->db->fieldExists($col, 'ml_scan_results')) {
                $this->forge->dropColumn('ml_scan_results', $col);
            }
        }
    }
}

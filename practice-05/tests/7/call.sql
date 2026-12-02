BEGIN;

CALL add_typeface(
    'Testov-Updated', 'Alex-Updated', 'Middle', 'P05 Updated Foundry',
    'practice05-suite@example.test',
    'P05 Suite Category A', 'Updated category', 'updated.svg',
    'P05 Suite Family A', 2025, 'Updated family',
    'P05 Suite Regular', 150000,
    'P05 Suite Format A', 2025, 'Updated format', false,
    'p05b', 'P05 Suite Weight A', 'P05 Suite Slope A'
);

CALL add_typeface(
    'Testov-Updated', 'Alex-Updated', NULL, 'P05 Updated Foundry',
    'practice05-suite@example.test',
    'P05 Suite Category A', NULL, NULL,
    'P05 Suite Family A', NULL, NULL,
    'P05 Suite Regular', 150000,
    'P05 Suite Format A', NULL, NULL, false,
    'p05b', 'P05 Suite Weight A', 'P05 Suite Slope A'
);

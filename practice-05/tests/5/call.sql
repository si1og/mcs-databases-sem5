BEGIN;

CALL add_typeface(
    'Testov', 'Alex', NULL, 'P05 Suite Foundry',
    'practice05-suite@example.test',
    'P05 Suite Category A', NULL, NULL,
    'P05 Suite Family A', NULL, NULL,
    'P05 Suite Regular', 100000,
    'P05 Suite Format A', NULL, NULL, true,
    'p05a', 'P05 Suite Weight A', 'P05 Suite Slope A'
);

CALL add_typeface(
    'Second', 'Author', NULL, 'P05 Suite Foundry',
    'practice05-suite-second@example.test',
    'P05 Suite Category A', NULL, NULL,
    'P05 Suite Family C', NULL, NULL,
    'P05 Suite Italic', 130000,
    'P05 Suite Format A', NULL, NULL, true,
    'p05a', 'P05 Suite Weight A', 'P05 Suite Slope A'
);

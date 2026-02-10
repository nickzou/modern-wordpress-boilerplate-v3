<?php

test('example: true is true', function () {
    expect(true)->toBeTrue();
});

test('example: string contains substring', function () {
    expect('Modern WordPress Boilerplate')->toContain('WordPress');
});

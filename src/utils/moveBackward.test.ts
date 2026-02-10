import { describe, it, expect } from 'vitest';
import moveBackward from './moveBackward';

describe('moveBackward', () => {
	it('swaps an item with the previous one', () => {
		const result = moveBackward({ index: 2, list: ['a', 'b', 'c'] });
		expect(result).toEqual(['a', 'c', 'b']);
	});

	it('does nothing when item is already first', () => {
		const result = moveBackward({ index: 0, list: ['a', 'b', 'c'] });
		expect(result).toEqual(['a', 'b', 'c']);
	});

	it('does not mutate the original array', () => {
		const original = ['a', 'b', 'c'];
		moveBackward({ index: 1, list: original });
		expect(original).toEqual(['a', 'b', 'c']);
	});
});

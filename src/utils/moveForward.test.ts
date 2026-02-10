import { describe, it, expect } from 'vitest';
import moveForward from './moveForward';

describe('moveForward', () => {
	it('swaps an item with the next one', () => {
		const result = moveForward({ index: 0, list: ['a', 'b', 'c'] });
		expect(result).toEqual(['b', 'a', 'c']);
	});

	it('does nothing when item is already last', () => {
		const result = moveForward({ index: 2, list: ['a', 'b', 'c'] });
		expect(result).toEqual(['a', 'b', 'c']);
	});

	it('returns empty array as-is', () => {
		const result = moveForward({ index: 0, list: [] });
		expect(result).toEqual([]);
	});

	it('does not mutate the original array', () => {
		const original = ['a', 'b', 'c'];
		moveForward({ index: 0, list: original });
		expect(original).toEqual(['a', 'b', 'c']);
	});
});

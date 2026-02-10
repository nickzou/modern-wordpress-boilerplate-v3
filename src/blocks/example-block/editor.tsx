import { registerBlockType } from '@wordpress/blocks';
import { useBlockProps, RichText } from '@wordpress/block-editor';

import metadata from './block.json';

interface Attributes {
	heading: string;
	content: string;
}

registerBlockType<Attributes>(metadata.name, {
	attributes: {
		heading: {
			type: 'string',
			default: '',
		},
		content: {
			type: 'string',
			default: '',
		},
	},

	edit({ attributes, setAttributes }) {
		const blockProps = useBlockProps({
			className: 'tw:p-6 tw:border tw:border-gray-200 tw:rounded-lg',
		});

		return (
			<div {...blockProps}>
				<RichText
					tagName="h3"
					className="tw:text-xl tw:font-bold tw:mb-2"
					value={attributes.heading}
					onChange={(heading: string) => setAttributes({ heading })}
					placeholder="Block heading..."
				/>
				<RichText
					tagName="p"
					className="tw:text-base tw:text-gray-600"
					value={attributes.content}
					onChange={(content: string) => setAttributes({ content })}
					placeholder="Block content..."
				/>
			</div>
		);
	},

	// Server-side render via render.php — no save needed
	save() {
		return null;
	},
});

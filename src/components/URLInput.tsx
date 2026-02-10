import { URLInput as WPURLInput } from '@wordpress/block-editor';
import type { ComponentProps } from 'react';

const URLInput = (props: ComponentProps<typeof WPURLInput>) => {
	return (
		<WPURLInput
			{...props}
			className="tw:[&_input]:!border-2 tw:[&_input]:!border-solid tw:[&_input]:!border-gray-300 tw:[&_input]:!rounded tw:[&_input]:!p-2 tw:[&_input]:!w-full"
		/>
	);
};

export default URLInput;

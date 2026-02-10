import type { ComponentProps } from 'react';

const Textarea = (props: ComponentProps<'textarea'>) => {
	return (
		<textarea
			{...props}
			className="tw:w-full tw:rounded tw:border-2 tw:border-solid tw:border-gray-300 tw:p-2"
		/>
	);
};

export default Textarea;

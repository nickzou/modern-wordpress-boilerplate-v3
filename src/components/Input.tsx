import type { ComponentProps } from 'react';

const Input = (props: ComponentProps<'input'>) => {
	return (
		<input
			{...props}
			className="tw:w-full tw:rounded tw:border-2 tw:border-solid tw:border-gray-300 tw:p-2"
		/>
	);
};

export default Input;

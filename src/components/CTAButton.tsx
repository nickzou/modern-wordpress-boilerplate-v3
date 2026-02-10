import type { ComponentProps } from 'react';

const CTAButton = ({ children, ...props }: ComponentProps<'button'>) => {
	return (
		<button
			{...props}
			className="tw:w-full tw:cursor-pointer tw:rounded tw:bg-gray-300 tw:px-4 tw:py-2 tw:text-center tw:text-black"
		>
			{children}
		</button>
	);
};

export default CTAButton;

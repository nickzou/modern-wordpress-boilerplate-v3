import type { ComponentProps } from 'react';

const SquareButton = ({ className, children, ...props }: ComponentProps<'button'>) => {
	return (
		<button
			{...props}
			className={`tw:flex tw:aspect-square tw:w-8 tw:cursor-pointer tw:items-center tw:justify-center tw:rounded tw:border tw:border-solid tw:border-gray-300 tw:text-black tw:transition-[hover] tw:duration-100 tw:hover:bg-gray-200 tw:disabled:cursor-not-allowed tw:disabled:border-gray-200 tw:disabled:text-gray-200 tw:disabled:hover:bg-transparent ${className ?? ''}`}
		>
			{children}
		</button>
	);
};

export default SquareButton;

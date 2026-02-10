import type { ComponentProps } from 'react';

const Button = ({ className, children, ...props }: ComponentProps<'button'>) => {
	return (
		<button
			{...props}
			className={`tw:cursor-pointer tw:rounded tw:border tw:border-solid tw:border-blue-500 tw:bg-white/70 tw:px-3 tw:py-2 tw:text-blue-500 tw:disabled:cursor-not-allowed tw:disabled:border-gray-200 tw:disabled:text-gray-200 ${className ?? ''}`}
		>
			{children}
		</button>
	);
};

export default Button;

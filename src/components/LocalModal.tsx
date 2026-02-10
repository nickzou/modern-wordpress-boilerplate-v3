import type { ReactNode } from 'react';

const LocalModal = ({ children }: { children: ReactNode }) => {
	return (
		<div className="tw:absolute tw:left-1/2 tw:top-1/2 tw:z-10 tw:flex tw:w-full tw:-translate-x-1/2 tw:-translate-y-1/2 tw:flex-col tw:gap-y-2 tw:rounded tw:bg-white tw:p-2 tw:shadow">
			{children}
		</div>
	);
};

export default LocalModal;

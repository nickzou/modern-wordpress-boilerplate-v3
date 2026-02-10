import type { ReactNode } from 'react';

type Props = {
	name: string;
	children: ReactNode;
};

const BlockWrapper = ({ name, children }: Props) => {
	return (
		<div className="tw:flex tw:flex-col tw:items-center tw:justify-center tw:gap-y-3 tw:p-3">
			<div className="tw:w-1/2 tw:border-b tw:border-solid tw:border-gray-300 tw:px-5 tw:pb-3 tw:text-center tw:text-sm tw:uppercase tw:tracking-wider tw:text-gray-300 tw:md:max-w-[275px]">
				{name}
			</div>
			<div className="tw:w-full">{children}</div>
		</div>
	);
};

export default BlockWrapper;

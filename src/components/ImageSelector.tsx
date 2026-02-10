import { MediaUpload, MediaUploadCheck } from '@wordpress/block-editor';
import type MediaUploadObject from '../types/blocks/MediaUploadObject';
import Button from './Button';

type Props = {
	hasImage: boolean;
	handleSelect: (image: MediaUploadObject) => void;
	handleRemove: () => void;
	image: Partial<MediaUploadObject>;
};

const ImageSelector = ({ hasImage, handleSelect, image, handleRemove }: Props) => {
	return (
		<div className="tw:relative tw:flex tw:aspect-square tw:min-h-64 tw:items-center tw:justify-center tw:gap-x-2 tw:overflow-hidden tw:rounded tw:bg-gray-100 tw:lg:aspect-auto tw:lg:h-full tw:lg:pl-1.5">
			{!hasImage && (
				<MediaUploadCheck>
					<MediaUpload
						allowedTypes={['image']}
						onSelect={handleSelect}
						value={image.id}
						render={({ open }) => (
							<Button type="button" onClick={open} className="tw:z-[2]">
								Select image
							</Button>
						)}
					/>
				</MediaUploadCheck>
			)}
			{hasImage && (
				<>
					<MediaUploadCheck>
						<MediaUpload
							allowedTypes={['image']}
							onSelect={handleSelect}
							value={image.id}
							render={({ open }) => (
								<Button type="button" onClick={open} className="tw:z-[2]">
									Replace image
								</Button>
							)}
						/>
					</MediaUploadCheck>
					<MediaUploadCheck>
						<button
							type="button"
							onClick={handleRemove}
							className="tw:z-[2] tw:cursor-pointer tw:rounded tw:border tw:border-solid tw:border-blue-500 tw:bg-white/70 tw:px-3 tw:py-2 tw:text-blue-500"
						>
							Remove image
						</button>
					</MediaUploadCheck>
				</>
			)}
			{hasImage && (
				<img
					src={image.url}
					alt="Currently Selected"
					className="tw:absolute tw:z-[0] tw:max-h-full tw:max-w-full"
				/>
			)}
		</div>
	);
};

export default ImageSelector;

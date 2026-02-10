import Input from './Input';
import SquareButton from './SquareButton';

type BaseListItemProps = {
	value: string;
	placeholder?: string;
	onChange: (value: string) => void;
};

type EditProps = BaseListItemProps & {
	variant: 'edit';
	onRemove: () => void;
};

type AddProps = BaseListItemProps & {
	variant: 'add';
	onAdd: () => void;
	disabled?: boolean;
};

type ListItemProps = EditProps | AddProps;

const ListItem = (props: ListItemProps) => {
	const { value, placeholder = 'Add a list item', onChange, variant } = props;

	return (
		<div className="tw:flex tw:items-center tw:justify-center tw:gap-x-1">
			<Input
				placeholder={placeholder}
				value={value}
				onChange={(e) => onChange(e.target.value)}
			/>
			<SquareButton
				className="tw:h-full"
				disabled={variant === 'add' ? props.disabled : false}
				onClick={variant === 'edit' ? props.onRemove : props.onAdd}
			>
				{variant === 'edit' ? '\u00D7' : '+'}
			</SquareButton>
		</div>
	);
};

export default ListItem;

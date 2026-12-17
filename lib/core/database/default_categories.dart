typedef DefaultCategory = ({String name, String color, String type});

const String adminFeeCategoryName = 'Admin Fee';
const String adminFeeCategoryColor = '#8C6B6B';

const List<DefaultCategory> defaultCategories = [
  (name: 'Food & Drink', color: '#CC7358', type: 'expense'),
  (name: 'Groceries', color: '#7D9B76', type: 'expense'),
  (name: 'Transport', color: '#4A7C8C', type: 'expense'),
  (name: 'Housing', color: '#B5847A', type: 'expense'),
  (name: 'Shopping', color: '#6B7C8D', type: 'expense'),
  (name: 'Entertainment', color: '#9B6B8C', type: 'expense'),
  (name: 'Subscription', color: '#7B6D8D', type: 'expense'),
  (name: 'Other', color: '#8C8C7B', type: 'expense'),
  (name: 'Salary', color: '#6B8C5F', type: 'income'),
  (name: 'Freelance', color: '#5B7A8C', type: 'income'),
  (name: 'Other Income', color: '#7A8C6B', type: 'income'),
  (name: adminFeeCategoryName, color: adminFeeCategoryColor, type: 'expense'),
];

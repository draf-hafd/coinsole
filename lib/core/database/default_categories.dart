typedef DefaultCategory = ({String name, String color, String type});

const String adminFeeCategoryName = 'Admin Fee';
const String adminFeeCategoryColor = '#8C6B6B';

const List<DefaultCategory> defaultCategories = [
  (name: 'Housing & Household', color: '#B5847A', type: 'expense'),
  (name: 'Groceries', color: '#7D9B76', type: 'expense'),
  (name: 'Meals & Snacks', color: '#CC7358', type: 'expense'),
  (name: 'Transport', color: '#4A7C8C', type: 'expense'),
  (name: 'Selfcare & Health', color: '#A0856C', type: 'expense'),
  (name: 'Shopping & Hobbies', color: '#9B6B8C', type: 'expense'),
  (name: 'Digital & Subscriptions', color: '#7B6D8D', type: 'expense'),
  (name: 'Family & Social', color: '#C1666B', type: 'expense'),
  (name: 'Other', color: '#8C8C7B', type: 'expense'),
  (name: adminFeeCategoryName, color: adminFeeCategoryColor, type: 'expense'),
  (name: 'Salary', color: '#6B8C5F', type: 'income'),
  (name: 'Other Income', color: '#7A8C6B', type: 'income'),
];

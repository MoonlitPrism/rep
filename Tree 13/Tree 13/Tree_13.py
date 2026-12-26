class Node:
    __slots__ = ('value', 'color', 'left', 'right', 'parent')

    def __init__(self, value, color='Красный', parent=None):
        self.value = value
        self.color = color
        self.left = None
        self.right = None
        self.parent = parent


class RedBlackTree:

    def __init__(self):
        self.root = None

    def search(self, value):
        current = self.root
        while current is not None:
            if value == current.value:
                return current
            elif value < current.value:
                current = current.left
            else:
                current = current.right
        return None

    def insert(self, value):
        new_node = Node(value, color='Красный')
        if self.root is None:
            self.root = new_node
            self.root.color = 'Чёрный'
            return

        current = self.root
        parent = None
        while current is not None:
            parent = current
            if value < current.value:
                current = current.left
            elif value > current.value:
                current = current.right
            else:
                return

        new_node.parent = parent
        if value < parent.value:
            parent.left = new_node
        else:
            parent.right = new_node

        self._fix_insert(new_node)

    def _fix_insert(self, node):
        while node.parent is not None and node.parent.color == 'Красный':
            parent = node.parent
            grandparent = parent.parent

            if parent is grandparent.left:
                uncle = grandparent.right

                if uncle is not None and uncle.color == 'Красный':
                    parent.color = 'Чёрный'
                    uncle.color = 'Чёрный'
                    grandparent.color = 'Красный'
                    node = grandparent
                else:
                    if node is parent.right:
                        node = parent
                        self._rotate_left(node)
                        parent = node.parent
                        grandparent = parent.parent
                    parent.color = 'Чёрный'
                    grandparent.color = 'Красный'
                    self._rotate_right(grandparent)
            else:
                uncle = grandparent.left

                if uncle is not None and uncle.color == 'Красный':
                    parent.color = 'Чёрный'
                    uncle.color = 'Чёрный'
                    grandparent.color = 'Красный'
                    node = grandparent
                else:
                    if node is parent.left:
                        node = parent
                        self._rotate_right(node)
                        parent = node.parent
                        grandparent = parent.parent
                    parent.color = 'Чёрный'
                    grandparent.color = 'Красный'
                    self._rotate_left(grandparent)

        self.root.color = 'Чёрный'

    def _rotate_left(self, x):
        y = x.right
        x.right = y.left
        if y.left is not None:
            y.left.parent = x

        y.parent = x.parent
        if x.parent is None:
            self.root = y
        elif x is x.parent.left:
            x.parent.left = y
        else:
            x.parent.right = y

        y.left = x
        x.parent = y

    def _rotate_right(self, x):
        y = x.left
        x.left = y.right
        if y.right is not None:
            y.right.parent = x

        y.parent = x.parent
        if x.parent is None:
            self.root = y
        elif x is x.parent.right:
            x.parent.right = y
        else:
            x.parent.left = y

        y.right = x
        x.parent = y

    def black_height(self):
        bh = 0
        current = self.root
        while current is not None:
            if current.color == 'Чёрный':
                bh += 1
            current = current.left
        return bh

    def display(self, node=None, prefix='', is_left=True, is_root=True):
        if node is None and is_root:
            node = self.root
            if node is None:
                print("Дерево пустое")
                return

        if node is None:
            return

        if is_root:
            print(f"{node.value} [{node.color}]")
        else:
            print(prefix + ('├── ' if is_left else '└── ') + f"{node.value} [{node.color}]")

        if node.left is None and node.right is None:
            return

        new_prefix = prefix + ('│   ' if not is_root and is_left else '    ')

        if node.left is not None:
            self.display(node.left, new_prefix, True, False)
        if node.right is not None:
            self.display(node.right, new_prefix, False, False)

if __name__ == '__main__':
    tree = RedBlackTree()
    for v in [31, 38, 21, 24, 14, 9, 19, 15, 18, 16, 20, 44, 37, 41]:
        tree.insert(v)

    tree.display()
    print("Чёрная высота:", tree.black_height())

    for val in [18, 44, 19]:
        node = tree.search(val)
        print(val, "->", "Найдено" if node else "Не найдено")
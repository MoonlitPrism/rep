class Node:
    __slots__ = ("key", "left", "right", "height")

    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None
        self.height = 1

    def __repr__(self):
        return f"Node({self.key}, h={self.height})"


class AVLTree:

    def __init__(self):
        self.root = None

    @staticmethod
    def _height(node):
        return node.height if node else 0

    @staticmethod
    def _balance_factor(node):
        if node is None:
            return 0
        return AVLTree._height(node.right) - AVLTree._height(node.left)

    def _update_height(self, node):
        node.height = 1 + max(self._height(node.left), self._height(node.right))

    def _rotate_left(self, x):
        y = x.right
        x.right = y.left
        y.left = x
        self._update_height(x)
        self._update_height(y)
        return y

    def _rotate_right(self, y):
        x = y.left
        y.left = x.right
        x.right = y
        self._update_height(y)
        self._update_height(x)
        return x

    def _rebalance(self, node):
        if node is None:
            return None
        self._update_height(node)
        bf = self._balance_factor(node)

        if bf < -1:
            if self._balance_factor(node.left) > 0:
                node.left = self._rotate_left(node.left)
            return self._rotate_right(node)

        if bf > 1:
            if self._balance_factor(node.right) < 0:
                node.right = self._rotate_right(node.right)
            return self._rotate_left(node)

        return node

    def search(self, key):
        current = self.root
        while current is not None:
            if key == current.key:
                return current
            current = current.left if key < current.key else current.right
        return None

    def insert(self, key):
        self.root = self._insert(self.root, key)

    def _insert(self, node, key):
        if node is None:
            return Node(key)
        if key < node.key:
            node.left = self._insert(node.left, key)
        elif key > node.key:
            node.right = self._insert(node.right, key)
        else:
            return node
        return self._rebalance(node)

    def delete(self, key):
        self.root = self._delete(self.root, key)

    def _delete(self, node, key):
        if node is None:
            return None

        if key < node.key:
            node.left = self._delete(node.left, key)
        elif key > node.key:
            node.right = self._delete(node.right, key)
        else:
            if node.left is None:
                return node.right
            if node.right is None:
                return node.left

            successor = self._min_node(node.right)
            node.key = successor.key
            node.right = self._delete(node.right, successor.key)

        return self._rebalance(node)

    @staticmethod
    def _min_node(node):
        while node.left is not None:
            node = node.left
        return node

    def height(self):
        return self._height(self.root)

    def _check_avl(self, node):
        if node is None:
            return True
        if abs(self._balance_factor(node)) > 1:
            return False
        return self._check_avl(node.left) and self._check_avl(node.right)

    def is_avl(self):
        return self._check_avl(self.root)

    def display(self):
        if self.root is None:
            print("(дерево пусто)")
            return
        self._display(self.root, 0)

    def _display(self, node, level):
        if node is None:
            return
        self._display(node.right, level + 1)
        print("    " * level + f"{node.key}")
        self._display(node.left, level + 1)


if __name__ == "__main__":
    tree = AVLTree()

    keys = [31, 38, 21, 24, 14, 9, 19, 15, 18, 16, 20, 44, 37, 41]
    for k in keys:
        tree.insert(k)

    print("=== Дерево после вставки ===")
    tree.display()
    print("AVL:", tree.is_avl())

    print("\n=== Поиск ===")
    print("Поиск 44:", tree.search(44))
    print("Поиск 16:", tree.search(16))

    print("\n=== Удаление 37 ===")
    tree.delete(37)
    tree.display()
    print("AVL:", tree.is_avl())

    print("\n=== Удаление 19 ===")
    tree.delete(19)
    tree.display()
    print("AVL:", tree.is_avl())

    print("\n=== Удаление 18 ===")
    tree.delete(18)
    tree.display()
    print("AVL:", tree.is_avl())

    print("\n=== Высота дерева:", tree.height(), "===")
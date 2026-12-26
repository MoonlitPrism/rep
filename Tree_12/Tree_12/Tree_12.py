class Node:
    __slots__ = ("key", "left", "right", "red")

    def __init__(self, key, red=False):
        self.key = key
        self.left = None
        self.right = None
        self.red = red

    def __repr__(self):
        color = "R" if self.red else "B"
        return f"Node({self.key}, {color})"


class LeftLeaningRedBlackTree:

    def __init__(self):
        self.root = None

    @staticmethod
    def _is_red(node):
        return node is not None and node.red

    @staticmethod
    def _is_black(node):
        return not LeftLeaningRedBlackTree._is_red(node)

    @staticmethod
    def _rotate_left(h):
        x = h.right
        h.right = x.left
        x.left = h
        x.red = h.red
        h.red = True
        return x

    @staticmethod
    def _rotate_right(h):
        x = h.left
        h.left = x.right
        x.right = h
        x.red = h.red
        h.red = True
        return x

    @staticmethod
    def _flip_colors(h):
        h.red = not h.red
        if h.left is not None:
            h.left.red = not h.left.red
        if h.right is not None:
            h.right.red = not h.right.red

    def _fix_up(self, h):
        if self._is_red(h.right) and not self._is_red(h.left):
            h = self._rotate_left(h)
        if self._is_red(h.left) and self._is_red(h.left.left):
            h = self._rotate_right(h)
        if self._is_red(h.left) and self._is_red(h.right):
            self._flip_colors(h)
        return h

    def search(self, key):
        current = self.root
        while current is not None:
            if key == current.key:
                return current
            current = current.left if key < current.key else current.right
        return None

    def insert(self, key):
        self.root = self._insert(self.root, key)
        self.root.red = False

    def _insert(self, h, key):
        if h is None:
            return Node(key, red=True)
        if key < h.key:
            h.left = self._insert(h.left, key)
        elif key > h.key:
            h.right = self._insert(h.right, key)
        else:
            return h
        return self._fix_up(h)

    def display(self):
        if self.root is None:
            print("(дерево пусто)")
            return
        self._display(self.root, 0)

    def _display(self, node, level):
        if node is None:
            return
        self._display(node.right, level + 1)
        color = "R" if node.red else "B"
        print("    " * level + f"{node.key}({color})")
        self._display(node.left, level + 1)


if __name__ == "__main__":
    tree = LeftLeaningRedBlackTree()

    keys = [31, 38, 21, 24, 14, 9, 19, 15, 18, 16, 20, 44, 37, 41]
    for k in keys:
        tree.insert(k)

    print("=== Левостороннее КЧ-дерево ===")
    tree.display()

    print("\n=== Поиск ===")
    print("Поиск 44:", tree.search(44))
    print("Поиск 16:", tree.search(16))
    print("Поиск 31:", tree.search(31))
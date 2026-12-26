class BTree:

    def __init__(self, value = None, link_left = None, link_right = None, link_parent = None):

        self.value = value
        self.link_left = link_left
        self.link_right = link_right
        self.link_parent = link_parent

    def search(self, value_search):

        node = self

        while node != None and value_search != node.value:

            if value_search < node.value:
                node = node.link_left

            else:
                node = node.link_right

        return node

    def minimum_node(self):

        node = self

        while node.link_left != None:

            node = node.link_left

        return node

    def maximum_node(self):

        node = self

        while node.link_right != None:
            node = node.link_right

        return node

    def add_node(self, value):

        new_node = BTree(value)
        current = self
        parent = None

        while current != None:

            parent = current

            if value < current.value:
                current = current.link_left

            else:
                current = current.link_right

        new_node.link_parent = parent

        if value < parent.value:
           parent.link_left = new_node

        else:
            parent.link_right = new_node

        return new_node

    def successor(self):

        if self.link_right != None:
            return self.link_right.minimum_node()

        else:
            current = self
            parent = current.link_parent

            while parent != None and current == parent.link_right:

                current = parent
                parent = parent.link_parent

            return parent

    def delete_node(self, value):

        node = self.search(value)

        if node == None:
            return self

        elif node.link_left == None and node.link_right == None:

            if node.link_parent == None:
                return None

            elif node == node.link_parent.link_left:
                node.link_parent.link_left = None

            else:
                node.link_parent.link_right = None

            return self

        elif node.link_left == None:
            child = node.link_right

            if node.link_parent == None:
                child.link_parent = None
                return child

            child.link_parent = node.link_parent

            if node == node.link_parent.link_left:
                node.link_parent.link_left = child

            else:
                node.link_parent.link_right = child

            return self

        if node.link_right == None:
            child = node.link_left

            if node.link_parent == None:
                child.link_parent = None
                return child

            child.link_parent = node.link_parent

            if node == node.link_parent.link_left:
                node.link_parent.link_left = child

            else:
                node.link_parent.link_right = child

            return self

        successor = node.successor()
        node.value = successor.value

        if successor.link_right != None:
            child = successor.link_right
            child.link_parent = successor.link_parent

            if successor == successor.link_parent.link_left:
                successor.link_parent.link_left = child

            else:
                successor.link_parent.link_right = child

        else:
            if successor == successor.link_parent.link_left:
                successor.link_parent.link_left = None

            else:
                successor.link_parent.link_right = None

        return self

    def print_tree(self, level = 0):

        if self.link_right != None:
            self.link_right.print_tree(level + 1)

        print("    " * level +str(self.value))

        if self.link_left != None:
            self.link_left.print_tree(level + 1)

size = int(input('Число узлов: '))
tree = []

for i in range(size):
    tree.append(int(input('Сами цисла: ')))

print("Список:", tree)

bt = BTree(tree[0])

for j in range(1, len(tree)):
    bt.add_node(tree[j])

print("\nПоиск:")

value_search = int(input("Значение для поиска: "))
found = bt.search(value_search)

if found != None:
    print("Узел найден.")

else:
    print("Такого узла нет в бинарном дереве.")

print("\nМинимальный узел:", bt.minimum_node().value)
print("Максимальный узел:", bt.maximum_node().value)

nodes_to_delete = []
size_delete = int(input('Число узлов для удаления: '))

for k in range(size_delete):
    nodes_to_delete.append(int(input('Сами цисла для удаления: ')))

print("Список чисел на удаление:", nodes_to_delete)

for value in nodes_to_delete:
    bt = bt.delete_node(value)

    print("\nУдалили:", value)

    if bt != None:
        print("Новый минимальный узел:", bt.minimum_node().value)
        print("Новый максимальный узел:", bt.maximum_node().value)

print("\nКонечное дерево, которое расположено в наклонной позиции (т.е. под углом на 90 градусов):")
bt.print_tree()
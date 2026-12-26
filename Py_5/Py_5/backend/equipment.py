from dataclasses import dataclass

@dataclass
class Equipment:
    id: int
    name: str
    category: str
    inventory_number: str
    location: str
    status: str
    responsible: str
    price: float

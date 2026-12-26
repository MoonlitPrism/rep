from dataclasses import dataclass

@dataclass
class Equipment:
    id: int
    name: str
    category: str
    inventory_number: str
    year: int
    status: str
    location: str
    responsible: str
    hours: int
    active: bool
    condition: int
    price: float
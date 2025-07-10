from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


class AccountStatementStatus(str, Enum):
    OPEN = "open"
    PAID = "paid"
    OVERDUE = "overdue"
    DISPUTED = "disputed"
    CANCELLED = "cancelled"


class TransactionType(str, Enum):
    INVOICE = "invoice"
    PAYMENT = "payment"
    CREDIT_NOTE = "credit_note"
    DEBIT_NOTE = "debit_note"
    ADJUSTMENT = "adjustment"


class SupplierTransaction(BaseModel):
    transaction_id: str
    transaction_type: TransactionType
    reference_number: str  # Número de factura, pago, etc.
    description: str
    amount: float
    currency: str = "MXN"
    transaction_date: datetime
    due_date: Optional[datetime] = None
    payment_date: Optional[datetime] = None
    status: str = "pending"  # pending, paid, overdue
    notes: Optional[str] = None


class PaymentRecord(BaseModel):
    payment_id: str
    payment_date: datetime
    amount: float
    payment_method: str  # transferencia, cheque, efectivo, etc.
    reference: Optional[str] = None
    bank_account: Optional[str] = None
    notes: Optional[str] = None


class SupplierAccountStatement(Document):
    statement_id: str = Field(..., description="ID único del estado de cuenta")
    
    # Relación con proveedor
    supplier_id: str = Field(..., description="ID del proveedor")
    supplier_name: str = Field(..., description="Nombre del proveedor")
    
    # Período
    period_start: datetime = Field(..., description="Inicio del período")
    period_end: datetime = Field(..., description="Fin del período")
    
    # Saldos
    opening_balance: float = 0
    closing_balance: float = 0
    total_purchases: float = 0
    total_payments: float = 0
    total_credits: float = 0
    total_debits: float = 0
    
    # Transacciones
    transactions: List[SupplierTransaction] = []
    payments: List[PaymentRecord] = []
    
    # Análisis de vencimientos
    current_amount: float = 0  # No vencido
    overdue_1_30: float = 0    # 1-30 días vencido
    overdue_31_60: float = 0   # 31-60 días vencido
    overdue_61_90: float = 0   # 61-90 días vencido
    overdue_over_90: float = 0 # Más de 90 días vencido
    
    # Estado
    status: AccountStatementStatus = AccountStatementStatus.OPEN
    
    # Configuración
    currency: str = "MXN"
    payment_terms: Optional[str] = None
    
    # Control
    generated_by: str = Field(..., description="Usuario que generó el estado")
    generated_at: datetime = Field(default_factory=datetime.utcnow)
    last_updated: Optional[datetime] = None
    
    # Notas
    notes: Optional[str] = None
    
    @property
    def total_overdue(self) -> float:
        """Total de saldo vencido"""
        return (
            self.overdue_1_30 + 
            self.overdue_31_60 + 
            self.overdue_61_90 + 
            self.overdue_over_90
        )
    
    @property
    def is_overdue(self) -> bool:
        """Indica si tiene saldo vencido"""
        return self.total_overdue > 0
    
    def calculate_aging(self):
        """Calcula el análisis de vencimientos"""
        current_date = datetime.utcnow()
        
        # Resetear valores
        self.current_amount = 0
        self.overdue_1_30 = 0
        self.overdue_31_60 = 0
        self.overdue_61_90 = 0
        self.overdue_over_90 = 0
        
        for transaction in self.transactions:
            if transaction.status == "pending" and transaction.due_date:
                days_overdue = (current_date - transaction.due_date).days
                
                if days_overdue <= 0:
                    self.current_amount += transaction.amount
                elif days_overdue <= 30:
                    self.overdue_1_30 += transaction.amount
                elif days_overdue <= 60:
                    self.overdue_31_60 += transaction.amount
                elif days_overdue <= 90:
                    self.overdue_61_90 += transaction.amount
                else:
                    self.overdue_over_90 += transaction.amount
    
    class Settings:
        name = "supplier_account_statements"
        indexes = [
            "statement_id",
            "supplier_id",
            "period_start",
            "period_end",
            "status"
        ]

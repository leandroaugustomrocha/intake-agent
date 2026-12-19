/** 
 * Shape of a purchase order as extracted by Claude and edited by the 
reviewer. 
 * Field names match the JSON schema in 
Intake_Document_Type__mdt.Purchase_Order. 
 */
public inherited sharing class PurchaseOrderDto {
    public String poNumber;
    public String orderDate;
    public String currencyCode;
    public Party buyer;
    public List<Line> lines;
    public HeaderScores confidence;
    // Filled by PurchaseOrderHandler, never by the model:
    public Id accountId;
    public HeaderFlags needsReview;
    public class Party {
        public String name;
        public String taxId;
    }
    public class Line {
        public String sku;
        public String description;
        public Decimal quantity;
        public Decimal unitPrice;
        public Decimal confidence;
        public Id productId;
        public String productName;
        public Boolean needsReview;
    }
    public class HeaderScores {
        public Decimal poNumber;
        public Decimal orderDate;
        public Decimal buyer;
    }
    public class HeaderFlags {
        public Boolean poNumber;
        public Boolean orderDate;
        public Boolean buyer;
    }
    public static PurchaseOrderDto parse(String jsonText) {
        return (PurchaseOrderDto) JSON.deserialize(jsonText, PurchaseOrderDto.class);
    }
}

query 62000 "NXT Item Sales Report"
{
    QueryType = Normal;

    elements
    {
        dataitem(Value_Entry; "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = filter('Sale'), "Expected Cost" = filter(false);
            column(Source_No_; "Source No.") { }
            column(Item_No_; "Item No.") { }
            column(Sales_Amount__Actual_; "Sales Amount (Actual)") { Method = Sum; }
            column(Cost_Amount__Actual_; "Cost Amount (Actual)") { Method = Sum; }
            column(Salespers__Purch__Code; "Salespers./Purch. Code") { }
            column(Valued_Quantity; "Valued Quantity") { Method = Sum; }
            column(Posting_Date; "Posting Date") { }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(ItemNo_Filter; "Item No.") { }
            filter(Source_No_Filter; "Source No.") { }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}
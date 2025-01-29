query 62002 "NXT Item Ledger Entry"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item_Ledger_Entry; "Item Ledger Entry")
        {
            column(Item_No_; "Item No.") { }
            column(Sales_Amount__Actual_; "Sales Amount (Actual)") { Method = Sum; }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(ItemNo_Filter; "Item No.") { }
        }
    }

    var

    trigger OnBeforeOpen()
    begin

    end;
}
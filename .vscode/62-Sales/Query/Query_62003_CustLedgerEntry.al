query 62003 "NXT Cust Ledger Entry"
{
    QueryType = Normal;

    elements
    {
        dataitem(Cust__Ledger_Entry; "Cust. Ledger Entry")
        {
            DataItemTableFilter = "Document Type" = filter(Invoice);
            column(Customer_No_; "Customer No.") { }
            column(Original_Amount; "Original Amount") { Method = Sum; }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(Customer_No_Filter; "Customer No.") { }
            filter(Remaining_Amount_Filter; "Remaining Amount")
            {
                ColumnFilter = Remaining_Amount_Filter = filter(<= 0);
            }
        }
    }

    var

    trigger OnBeforeOpen()
    begin

    end;
}
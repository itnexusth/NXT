/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62009 "NXT Item-Sales & Profit Report"
{
    Caption = 'Item-Sales & Profit report - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62009_Item-SalesProfitReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Integer; Integer)
        {
            DataItemTableView = sorting(Number) WHERE(Number = FILTER(1));

            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }

            dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
            {
                UseTemporary = true;
                column(ItemNo; "No.") { }
                column(Line_No_; "Line No.") { }
                column(MonthName; "Description 2") { }
                column(Item_Des; Description) { }
                column(SalesAmount; "Line Amount") { }
                column(ActualAmount; Amount) { }
                column(ProfitAmt; ProfitAmt) { }

                trigger OnAfterGetRecord()
                var
                    myInt: Integer;
                begin
                    Clear(ProfitAmt);
                    ProfitAmt := SalesInvoiceLineReport."Line Amount" - SalesInvoiceLineReport.Amount;
                end;
            }

            trigger OnAfterGetRecord()
            var
                i: Integer;
                DateFilter: Date;
                Litem: Record Item;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                Clear(FilterItem);
                Clear(SalesInvoiceLine);
                Line := 0;
                FilterItem.SetFilter(ItemNo_Filter, ItemFilter);
                FilterItem.Open();
                WHILE FilterItem.READ DO BEGIN
                    Litem.Reset();
                    Litem.Get(FilterItem.Item_No_);
                    for i := MonthStart to MonthEnd do begin
                        DateFilter := DMY2Date(1, i, YearFilter);
                        Clear(SalesInvoiceLine);
                        SalesInvoiceLine.SetFilter(ItemNo_Filter, '%1', FilterItem.Item_No_);
                        SalesInvoiceLine.SetFilter(Posting_Date_Filter, '%1..%2', DateFilter, CalcDate('CM', DateFilter));
                        SalesInvoiceLine.Open();
                        WHILE SalesInvoiceLine.READ DO BEGIN
                            Clear(SalesAmount);
                            Clear(ActualAmount);
                            ItemNo := SalesInvoiceLine.Item_No_;
                            SalesAmount := SalesInvoiceLine.Sales_Amount__Actual_;
                            ActualAmount := SalesInvoiceLine.Cost_Amount__Actual_;

                            Month := i;
                            case
                                Month of
                                1:
                                    begin
                                        MonthName := 'JAN';
                                    end;
                                2:
                                    begin
                                        MonthName := 'Feb';

                                    end;
                                3:
                                    begin
                                        MonthName := 'Mar';

                                    end;
                                4:
                                    begin
                                        MonthName := 'Apr';

                                    end;
                                5:
                                    begin
                                        MonthName := 'May';

                                    end;
                                6:
                                    begin
                                        MonthName := 'Jun';

                                    end;
                                7:
                                    begin
                                        MonthName := 'Jul';

                                    end;
                                8:
                                    begin
                                        MonthName := 'Aug';

                                    end;
                                9:
                                    begin
                                        MonthName := 'Sep';

                                    end;
                                10:
                                    begin
                                        MonthName := 'Oct';

                                    end;
                                11:
                                    begin
                                        MonthName := 'Nov';

                                    end;
                                12:
                                    begin
                                        MonthName := 'Dec';

                                    end;
                            end;

                            Line += 1;
                            SalesInvoiceLineReport.Init();
                            SalesInvoiceLineReport."Document No." := Format(Line);
                            SalesInvoiceLineReport."No." := ItemNo;
                            SalesInvoiceLineReport."Line No." := Line;
                            SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                            SalesInvoiceLineReport."Sell-to Customer No." := SalesInvoiceLine.Source_No_;
                            SalesInvoiceLineReport."Posting Date" := SalesInvoiceLine.Posting_Date;
                            SalesInvoiceLineReport.Description := Litem.Description;
                            SalesInvoiceLineReport."Description 2" := MonthName;
                            SalesInvoiceLineReport."Line Amount" := SalesAmount;
                            SalesInvoiceLineReport.Amount := Abs(ActualAmount);
                            SalesInvoiceLineReport.Insert(true);
                        end;
                    end;
                END;
                InsertSalesInvBeforePost();
            end;
        }


    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(YearFilter; YearFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Year Filter';
                }
                field(MonthStart; MonthStart)
                {
                    ApplicationArea = All;
                    Caption = 'Month Start';
                }
                field(MonthEnd; MonthEnd)
                {
                    ApplicationArea = All;
                    Caption = 'Month End';
                }
                field(ItemFilter; ItemFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Item No.';
                    TableRelation = Item."No.";
                }
            }
        }

        trigger OnOpenPage()
        begin
            YearFilter := Date2DMY(Today, 3);
            MonthStart := 1;
            MonthEnd := 12;
        end;
    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        ShowReportFilter := Format(MonthStart) + '/' + Format(YearFilter) + '...' + Format(MonthEnd) + '/' + Format(YearFilter);

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
        SalesInvoiceLineReport.DeleteAll(true);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        ShowReportFilter: Text[200];
        ItemNo: Code[20];
        Month: Integer;
        MonthName: Text;
        SalesAmount: Decimal;
        ActualAmount: Decimal;
        FilterItem: Query "NXT Item Sales Report";
        SalesInvoiceLine: Query "NXT Item Sales Report";
        ItemLedgerEntry: Query "NXT Item Ledger Entry";
        YearFilter, MonthStart, MonthEnd : Integer;
        Line: Integer;
        ItemFilter: Text;
        SalesHeader: Record "Sales Header";
        Salesline: Record "Sales Line";
        ProfitAmt: Decimal;

    procedure InsertSalesInvBeforePost()
    var
        i: integer;
        DateFilter, x : Date;
    begin
        for i := MonthStart to MonthEnd do begin
            DateFilter := DMY2Date(1, i, YearFilter);
            x := CalcDate('CM', DateFilter);
            Month := i;
            case
                Month of
                1:
                    begin
                        MonthName := 'JAN';
                    end;
                2:
                    begin
                        MonthName := 'Feb';

                    end;
                3:
                    begin
                        MonthName := 'Mar';

                    end;
                4:
                    begin
                        MonthName := 'Apr';

                    end;
                5:
                    begin
                        MonthName := 'May';

                    end;
                6:
                    begin
                        MonthName := 'Jun';

                    end;
                7:
                    begin
                        MonthName := 'Jul';

                    end;
                8:
                    begin
                        MonthName := 'Aug';

                    end;
                9:
                    begin
                        MonthName := 'Sep';

                    end;
                10:
                    begin
                        MonthName := 'Oct';

                    end;
                11:
                    begin
                        MonthName := 'Nov';

                    end;
                12:
                    begin
                        MonthName := 'Dec';
                    end;
            end;

            SalesHeader.Reset();
            SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Invoice);
            SalesHeader.SetFilter("Posting Date", '%1..%2', DateFilter, CalcDate('CM', DateFilter));
            SalesHeader.SetRange(Status, SalesHeader.Status::Released);
            if SalesHeader.FindFirst() then begin
                repeat
                    Salesline.Reset();
                    Salesline.SetRange("Document Type", SalesHeader."Document Type");
                    Salesline.SetRange("Document No.", SalesHeader."No.");
                    Salesline.SetRange(Type, Salesline.Type::Item);
                    // if ItemFilter <> '' then
                    //     Salesline.SetRange("No.", ItemFilter);
                    if Salesline.FindFirst() then begin
                        repeat
                            Line += 1;
                            SalesInvoiceLineReport.Reset();
                            SalesInvoiceLineReport.SetRange("No.", Salesline."No.");
                            SalesInvoiceLineReport.SetRange("Description 2", MonthName);
                            SalesInvoiceLineReport.SetFilter("Posting Date", '%1..%2', DateFilter, CalcDate('CM', DateFilter));
                            if SalesInvoiceLineReport.FindFirst() then begin
                                SalesInvoiceLineReport."Line Amount" += Salesline."Line Amount";
                                SalesInvoiceLineReport.Amount += Salesline.Quantity * Salesline."Unit Cost";
                                SalesInvoiceLineReport.Modify(true);
                            end
                            else begin
                                SalesInvoiceLineReport.Init();
                                SalesInvoiceLineReport."Document No." := Format(Line);
                                SalesInvoiceLineReport."No." := Salesline."No.";
                                SalesInvoiceLineReport."Line No." := Line;
                                SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                                SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
                                SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
                                SalesInvoiceLineReport.Amount := Salesline.Quantity * Salesline."Unit Cost";
                                SalesInvoiceLineReport.Description := Salesline.Description;
                                SalesInvoiceLineReport."Description 2" := MonthName;
                                SalesInvoiceLineReport.Insert(true);
                            end;
                        until Salesline.Next = 0;
                    end;
                until SalesHeader.Next = 0;
            end;


        end;
    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297
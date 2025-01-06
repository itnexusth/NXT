report 62002 "NXT Sales Vat"
{
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62002_SalesVat.rdl';
    PreviewMode = PrintLayout;
    PdfFontEmbedding = Yes;
    Caption = 'NXT Report Sales Vat';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = all;
    dataset
    {
        dataitem("BWK Tax Report Header"; "BWK Tax Report Header")
        {
            column(VATRegis; VATRegis)
            {
            }
            column(Name_CompanyInformation; Comtext[1])
            {
            }
            column(Address_CompanyInformation; Comtext[2])
            {
            }
            column(Address2_CompanyInformation; Comtext[3])
            {
            }
            column(City; CompanyInformation.City)
            {
            }
            column(PostCode; CompanyInformation."Post Code")
            {
            }
            column(VATRegistrationNo_CompanyInformation; Comtext[4])
            {
            }
            column(YesrPS; "BWK Year No.")
            {
            }
            column(MonthName_TaxReportHeader; "BWK Month Name")
            {
            }
            column(var_BrandNo; var_BrandNo)
            {
            }
            column(var_BrandName; var_BrandName)
            {
            }
            dataitem("BWK Tax Report Line"; "BWK Tax Report Line")
            {
                DataItemTableView = sorting("BWK Tax Invoice Date", "BWK Tax Invoice No.") where("BWK Send to Report" = const(true));
                DataItemLink = "BWK Tax Type" = field("BWK Tax Type"), "BWK Document No." = field("BWK Document No.");
                column(LineNo; LineNo)
                {
                }
                column(TaxInvoiceNo_TaxReportLine; "BWK Tax Invoice No.")
                {
                }
                column(TaxInvoiceDate_TaxReportLine; "BWK Tax Invoice Date")
                {
                }
                column(TaxInvoiceName_TaxReportLine; "BWK Tax Invoice Name")
                {
                }
                column(Establishment_TaxReportLine; "BWK Head Office")
                {
                }
                column(BranchNo_TaxReportLine; "BWK Branch Code")
                {
                }
                column(VATRegistrationNo_TaxReportLine; "BWK VAT Registration No.")
                {
                }
                column(Description_TaxReportLine; "BWK Description")
                {
                }
                column(BaseAmount_TaxReportLine; "BWK Base Amount")
                {
                }
                column(VATAmount_TaxReportLine; "BWK VAT Amount")
                {
                }
                column(Var_EstablishmentLine; Var_EstablishmentLine)
                {
                }
                column(Var_Branch; Var_Branch)
                {
                }
                column(VoucherNo_TaxReportLine; "BWK Voucher No.")
                {
                }
                column(SequenceNo_TaxReportLine; '')
                {
                }
                column(EntryNo_TaxReportLine; "BWK Entry No.")
                {
                }
                column(var_Row; var_Row)
                {
                }
                column(BWK_Customer_No_; "BWK Customer No.")
                {

                }
                column(NXT_Ship_to_address; ShiptoAddress)
                {

                }

                trigger OnAfterGetRecord()
                var
                    Shipto: Record "Ship-to Address";
                    lSalesInvoiceHeader: Record "Sales Invoice Header";
                    lSalesCrMemoHeader: Record "Sales Cr.Memo Header";
                begin
                    LineNo += 1;
                    clear(Var_EstablishmentLine);
                    Clear(Var_Branch);
                    if "BWK Head Office" then
                        Var_EstablishmentLine := '/'
                    else
                        Var_Branch := "BWK Branch Code";

                    // lSalesCrMemoHeader.Reset();
                    // // lSalesCrMemoHeader.SetFilter("No.", '%1',);
                    // Shipto.Reset();
                    ShiptoAddress := '';
                    if OptionShiptoCode = OptionShiptoCode::"Show Detail Customer" then begin
                        LCustomer.Reset();
                        LCustomer.SetFilter("No.", '%1', "BWK Tax Report Line"."BWK Customer No.");
                        if LCustomer.FindFirst() then begin
                            LShiptoAddress.Reset();
                            LShiptoAddress.SetFilter("Customer No.", '%1', LCustomer."Ship-to Code");
                            if LShiptoAddress.FindFirst() then begin
                                if LShiptoAddress.Name <> '' then
                                    ShiptoAddress := LShiptoAddress.Name;
                                if LShiptoAddress."Name 2" <> '' then
                                    ShiptoAddress += ' ' + LShiptoAddress."Name 2";
                            end;
                        end;
                    end;
                    if OptionShiptoCode = OptionShiptoCode::"Show Detail Customer & Address" then begin
                        LCustomer.Reset();
                        LCustomer.SetFilter("No.", '%1', "BWK Tax Report Line"."BWK Customer No.");
                        if LCustomer.FindFirst() then begin
                            LShiptoAddress.Reset();
                            LShiptoAddress.SetFilter("Customer No.", '%1', LCustomer."Ship-to Code");
                            if LShiptoAddress.FindFirst() then begin
                                if LShiptoAddress.Name <> '' then
                                    ShiptoAddress := LShiptoAddress.Name;
                                if LShiptoAddress."Name 2" <> '' then
                                    ShiptoAddress += ' ' + LShiptoAddress."Name 2";
                                if LShiptoAddress.Address <> '' then
                                    ShiptoAddress += ' ' + LShiptoAddress.Address;
                                if LShiptoAddress."Address 2" <> '' then
                                    ShiptoAddress += ' ' + LShiptoAddress."Address 2";
                            end;
                        end;
                    end;
                end;

                trigger OnPreDataItem()
                begin
                    //By Ying 16/6/2022
                    if gVATBusinessPostingGroup <> '' then
                        "BWK Tax Report Line".SetFilter("BWK VAT Business Posting Group", '%1', gVATBusinessPostingGroup);

                    If gVoucherPostingDate <> 0D Then
                        "BWK Tax Report Line".SetFilter("BWK Tax Invoice Date", '%1', gVoucherPostingDate);

                    //Insert 20240709 by NM for ASB2404-0525 >>>
                    if gVatProdPostingGroup <> '' then begin
                        "BWK Tax Report Line".SetFilter("BWK VAT Product Posting Group", '%1', gVatProdPostingGroup);
                    end;
                    //End insert 20240709 by NM for ASB2404-0525 <<<

                    IF var_Row = 0 then
                        var_Row := 30;
                end;

            }

            trigger OnAfterGetRecord()

            begin

                // if gVATBusinessPostingGroup = '' then
                //     Error('Pleased input "VAT Business Posting  Group" !');

                if not VATBusinessPostingGroup.GET(gVATBusinessPostingGroup) then
                    VATBusinessPostingGroup.init;

                Comtext[1] := VATBusinessPostingGroup."BWK Company Name (Thai)" + ' ' + VATBusinessPostingGroup."BWK Company Name 2 (Thai)";
                Comtext[2] := VATBusinessPostingGroup."BWK Company Address (Thai)";
                Comtext[3] := VATBusinessPostingGroup."BWK Company Address 2 (Thai)";
                Comtext[4] := VATBusinessPostingGroup."BWK VAT Registration No.";
                IF VATBusinessPostingGroup."BWK Head Office" then BEGIN
                    var_BrandNo := '';
                    var_BrandName := 'สำนักงานใหญ่';
                END
                ELSE BEGIN
                    var_BrandNo := VATBusinessPostingGroup."BWK Branch Code";
                    var_BrandName := 'สาขาที่ ';
                END;
                var_BrandAddress := VATBusinessPostingGroup."BWK Company Address (Thai)" + ' ';
                var_BrandAddress2 := VATBusinessPostingGroup."BWK Company Address 2 (Thai)" + ' ' + VATBusinessPostingGroup."BWK City (Thai)" + ' ' + VATBusinessPostingGroup."BWK Postcode";

                VATRegis := VATBusinessPostingGroup."BWK VAT Registration No.";

            end;
        }

    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options Filter';
                    field(gVATBusinessPostingGroup; gVATBusinessPostingGroup)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'VAT Business Posting Group';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            lrecVATBusinessPostingGroup: Record "VAT Business Posting Group";
                        begin
                            lrecVATBusinessPostingGroup.Reset();
                            if Page.RunModal(Page::"VAT Business Posting Groups", lrecVATBusinessPostingGroup) = Action::LookupOK then
                                gVATBusinessPostingGroup := lrecVATBusinessPostingGroup.Code;
                        end;

                        trigger OnValidate()
                        var
                            lrecVATBusinessPostingGroup: Record "VAT Business Posting Group";
                        begin
                            // If Not lrecVATBusinessPostingGroup.Get(gVATBusinessPostingGroup) then
                            //     Error('"VAT Business Posting Group" is incorrect!');
                        end;


                    }
                    //Insert 20240709 by NM for ASB2404-0525 >>>
                    field(gVatProdPostingGroup; gVatProdPostingGroup)
                    {
                        Caption = 'Gen Prod. Posting Group';
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            recVatProdPostingGroup: Record "VAT Product Posting Group";
                        begin
                            recVatProdPostingGroup.Reset();

                            if Page.RunModal(Page::"VAT Product Posting Groups", recVatProdPostingGroup) = Action::LookupOK then
                                gVatProdPostingGroup := recVatProdPostingGroup.Code;
                        end;
                    }
                    //End insert 20240709 by NM for ASB2404-0525 <<<

                    field(gVoucherPostingDate; gVoucherPostingDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posting Date';
                    }

                    field(var_Row; var_Row)
                    {
                        ApplicationArea = all;
                        Caption = 'Row Of Line';
                    }
                    field(OptionShiptoCode; OptionShiptoCode)
                    {
                        ApplicationArea = all;
                        Caption = 'Show Ship-to Code';
                    }
                }

            }
        }


    }


    trigger OnPreReport()
    begin

        CompanyInformation.GET;
        CompanyInformation.CALCFIELDS(Picture);
    end;


    var
        CompanyInformation: Record "Company Information";
        LineNo: Integer;
        Var_EstablishmentLine: Text[50];
        Var_Branch: Text[50];
        VATBusinessPostingGroup: Record "VAT Business Posting Group";
        var_BrandNo: Text[10];
        var_BrandName: Code[20];
        var_BrandAddress: Text;
        var_BrandAddress2: Text;
        VATRegis: Text;
        EntryNo: Integer;
        Comtext: Array[10] of text[250];
        gVATBusinessPostingGroup: Code[20];
        gVoucherPostingDate: date;
        var_Row: Integer;
        gVatProdPostingGroup: Code[20];//Insert 20240709 by NM for ASB2404-0525
        OptionShiptoCode: Option "Show Detail Customer","Show Detail Customer & Address";
        LCustomer: Record Customer;
        ShiptoName: Text[150];
        ShiptoAddress: Text[300];
        LShiptoAddress: Record "Ship-to Address";
}
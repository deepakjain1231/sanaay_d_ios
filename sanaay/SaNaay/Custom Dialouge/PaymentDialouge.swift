//
//  PaymentDialouge.swift
//  SaNaay
//
//  Created by DEEPAK JAIN on 14/11/24.
//

protocol delegatePaymentDetails {
    func selection_payment_details(amount: String, payment_mode: String)
}

import UIKit

class PaymentDialouge: UIViewController, UITextFieldDelegate {

    var str_total_amount = ""
    var str_payment_type = "cash"
    var is_enable_button = false
    var delegate: delegatePaymentDetails?
    @IBOutlet weak var view_main: UIView!
    @IBOutlet weak var lbl_title: UILabel!
    @IBOutlet weak var lbl_enter_amount_title: UILabel!
    @IBOutlet weak var txt_amount: UITextField!
    @IBOutlet weak var lbl_payment_method_title: UILabel!
    @IBOutlet weak var lbl_cash: UILabel!
    @IBOutlet weak var lbl_credit_debit: UILabel!
    @IBOutlet weak var lbl_upi: UILabel!
    @IBOutlet weak var img_cash: UIImageView!
    @IBOutlet weak var img_credit_debit: UIImageView!
    @IBOutlet weak var img_upi: UIImageView!
    @IBOutlet weak var btn_cash: UIControl!
    @IBOutlet weak var btn_credit_debit: UIControl!
    @IBOutlet weak var btn_upi: UIControl!
    @IBOutlet weak var btn_done: UIControl!
    @IBOutlet weak var constraint_view_main_Bottom: NSLayoutConstraint!
    @IBOutlet weak var constraint_btn_done_Bottom: NSLayoutConstraint!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.setupData()
        self.constraint_view_main_Bottom.constant = -screenHeight
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        self.view.backgroundColor = .clear
        self.perform(#selector(show_animation), with: nil, afterDelay: 0.1)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
            
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
        
    @objc func keyboardWillShow(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            self.constraint_view_main_Bottom.constant = keyboardSize.size.height/2
            self.view.layoutIfNeeded()
        }
    }
        
    @objc func keyboardWillHide(notification: Notification) {
        self.constraint_view_main_Bottom.constant = 0
        self.view.layoutIfNeeded()
    }
    
    func setupData() {
        self.txt_amount.delegate = self
        self.txt_amount.addDoneToolbar()
        self.btn_done.backgroundColor = AppColor.app_GreenColor.withAlphaComponent(0.5)
        self.txt_amount.addTarget(self, action: #selector(self.textField_DidChange_Editing(_:)), for: .editingChanged)
        self.constraint_btn_done_Bottom.constant = appDelegate.window?.safeAreaInsets.bottom ?? 20
        self.view_main.roundCorners(corners: [.topLeft, .topRight], radius: 16)
    }
    
    func enable_btn_done() {
        if (self.txt_amount.text ?? "").trimed() != "" && self.str_payment_type != "" {
            self.btn_done.backgroundColor = AppColor.app_GreenColor
        }
        else {
            self.btn_done.backgroundColor = AppColor.app_GreenColor.withAlphaComponent(0.4)
        }
    }
        
    @objc func show_animation() {
        UIView.animate(withDuration: 0.5, delay: 0, options: UIView.AnimationOptions.curveEaseInOut, animations: {
            self.constraint_view_main_Bottom.constant = 0
            self.view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            self.view.layoutIfNeeded()
        }) { (success) in
        }
    }
        
    func clkToClose(_ is_Action: Bool) {
        UIView.animate(withDuration: 0.5, delay: 0, options: UIView.AnimationOptions.curveEaseInOut, animations: {
            self.constraint_view_main_Bottom.constant = -screenHeight
            self.view.backgroundColor = UIColor.black.withAlphaComponent(0.0)
            self.view.layoutIfNeeded()
        }) { (success) in
            self.willMove(toParent: nil)
            self.view.removeFromSuperview()
            self.removeFromParent()
            
            if is_Action {
                self.delegate?.selection_payment_details(amount: self.str_total_amount, payment_mode: self.str_payment_type)
            }
        }
    }
    
    // MARK: - UITextField Deelgate Datasource Method
    
    @objc func textField_DidChange_Editing(_ textField: UITextField) {
        self.str_total_amount = textField.text ?? ""
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        self.str_total_amount = textField.text ?? ""
        self.enable_btn_done()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
        
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */

    @IBAction func btn_cash_action(_ sender: UIControl) {
        self.view.endEditing(true)
        self.str_payment_type = "cash"
        self.img_cash.image = UIImage(named: "icon_selected")
        self.img_upi.image = UIImage(named: "icon_unselected")
        self.img_credit_debit.image = UIImage(named: "icon_unselected")
        self.enable_btn_done()
    }
    
    @IBAction func btn_credit_debit_action(_ sender: UIControl) {
        self.view.endEditing(true)
        self.str_payment_type = "credit_debit"
        self.img_cash.image = UIImage(named: "icon_unselected")
        self.img_upi.image = UIImage(named: "icon_unselected")
        self.img_credit_debit.image = UIImage(named: "icon_selected")
        self.enable_btn_done()
    }
    
    @IBAction func btn_upi_action(_ sender: UIControl) {
        self.view.endEditing(true)
        self.str_payment_type = "upi"
        self.img_cash.image = UIImage(named: "icon_unselected")
        self.img_upi.image = UIImage(named: "icon_selected")
        self.img_credit_debit.image = UIImage(named: "icon_unselected")
        self.enable_btn_done()
    }

    @IBAction func btn_Continue_action(_ sender: UIControl) {
        self.view.endEditing(true)
        self.clkToClose(true)
    }
    
    @IBAction func btn_Close_action(_ sender: UIControl) {
        self.view.endEditing(true)
        self.clkToClose(false)
    }
    
}



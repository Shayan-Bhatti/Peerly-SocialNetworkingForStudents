//
//  profileSettingVC.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-30.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class profileSettingVC: UIViewController {
    var currentUserImgURL: String!
    var userUsername: String!
    @IBOutlet weak var userImage: UIImageView!
    
    @IBOutlet weak var usernameLabel: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        getUserData()

        // Do any additional setup after loading the view.
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "backtoLogin" {
            let destinationVC = segue.destination
            destinationVC.hidesBottomBarWhenPushed = true
        }
    }

    func getUserData(){
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        Database.database().reference().child("users").child(userUid!).observe(DataEventType.value, with: { snapshot in
            if let postDict = snapshot.value as? [String : AnyObject] {
                self.currentUserImgURL = (postDict["userProfilePicture"] as! String)
                self.userUsername = (postDict["username"] as! String)
                self.uploadUserData(self.currentUserImgURL, self.userUsername)
            }
        })
        
    }
        func uploadUserData(_ userImageUrl: String, _ userUsernameText: String){
            let httpsReference = Storage.storage().reference(forURL: userImageUrl)
            
            httpsReference.getData(maxSize: 1 * 1024 * 1024) { data, error in
                if let error = error {
                    // Uh-oh, an error occurred!
                } else {
                    // Data for "images/island.jpg" is returned
                    let image = UIImage(data: data!)
                    self.userImage.image = image
                    self.usernameLabel.text = userUsernameText
                }
            }
        }
    
    @IBAction func signOutPressed(_ sender: Any) {
        
            KeychainWrapper.standard.removeObject(forKey: "KEY_UID")
            do {
                try Auth.auth().signOut()
            } catch let signOutError as NSError {
                print("Error signing out: %@", signOutError)
            }
            dismiss(animated: true, completion: nil)
        performSegue(withIdentifier: "backtoLogin", sender: nil)
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

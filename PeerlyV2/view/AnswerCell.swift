//
//  AnswerCell.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-29.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class AnswerCell: UITableViewCell {
    @IBOutlet weak var userProfilePicture: UIImageView!
    @IBOutlet weak var username: UILabel!
    @IBOutlet weak var postText: UILabel!
    @IBOutlet weak var courseTargetButton: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    var post: Post!
    func makeCell(post : Post){
      self.post = post
        self.username.text = post.username
        self.postText.text = post.postText
        
        let ref = Storage.storage().reference(forURL: post.userProfilePicture)
         ref.getData(maxSize: 1_00_000_000, completion: { (data, error) in
            if error != nil{
                print("imageLoadError -> Could Not Load")
            }else{
                if let imageData = data{
                    if let image = UIImage(data: imageData){
                        self.userProfilePicture.image = image
                    }
                }
            }
        })
        
    }

}

class BaseSerializer
  include JSONAPI::Serializer

  def self.attributes_only(object_or_collection)
    if object_or_collection.respond_to?(:each)
      new(object_or_collection).serializable_hash[:data].pluck(:attributes)
    else
      new(object_or_collection).serializable_hash[:data][:attributes]
    end
  end
end
